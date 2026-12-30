local index = require("awesome.core.index")
local tree = require("awesome.core.tree")
local vcs = require("awesome.core.vcs")
local util = require("awesome.util")

local M = {
  _win = nil,
  _buf = nil,
  _expanded = {},
  _cursor_id = nil,
  _lines = {},
  _ns = vim.api.nvim_create_namespace("awesome.panel"),
  _autocmds = nil,
}

local KIND_HL = {
  list = "AwesomePanelList",
  section = "AwesomePanelSection",
  entry = "AwesomePanelEntry",
  empty = "AwesomePanelSection",
}

function M.define_highlights()
  vim.api.nvim_set_hl(0, "AwesomePanelList", { link = "Title", default = true })
  vim.api.nvim_set_hl(0, "AwesomePanelSection", { link = "Special", default = true })
  vim.api.nvim_set_hl(0, "AwesomePanelEntry", { link = "Normal", default = true })
end

local function status_marker(list)
  if not list.cloned then
    return "?"
  end
  local st = vcs.status(list.path)
  if st == "dirty" then
    return "*"
  end
  if st == "ahead" then
    return "+"
  end
  return ""
end

function M.is_open()
  return M._win ~= nil and vim.api.nvim_win_is_valid(M._win)
end

local function current_line()
  if not M.is_open() then
    return nil
  end
  local lnum = vim.api.nvim_win_get_cursor(M._win)[1]
  return M._lines[lnum], lnum
end

function M.current()
  if M._win == vim.api.nvim_get_current_win() then
    return current_line()
  end
end

function M.render()
  if not M.is_open() then
    return
  end
  local idx = index.load() or { lists = {} }
  local lines = tree.build_lines(idx, M._expanded, status_marker)
  if #lines == 0 then
    lines = {
      {
        id = "empty",
        kind = "empty",
        depth = 0,
        label = "no lists indexed yet - :Awesome refresh",
        has_children = false,
      },
    }
  end
  local prev = current_line()
  M._lines = lines
  local buf = M._buf
  vim.bo[buf].modifiable = true
  local text = {}
  for _, l in ipairs(lines) do
    table.insert(text, string.rep("  ", l.depth) .. l.label)
  end
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, text)
  vim.bo[buf].modifiable = false
  vim.api.nvim_buf_clear_namespace(buf, M._ns, 0, -1)
  for i, l in ipairs(lines) do
    vim.api.nvim_buf_set_extmark(buf, M._ns, i - 1, 0, {
      end_col = #text[i],
      hl_group = KIND_HL[l.kind] or "Normal",
    })
  end
  local want = (prev and prev.id) or M._cursor_id
  local lnum = tree.find_line(lines, want) or tree.find_line(lines, M._cursor_id) or 1
  M._cursor_id = lines[lnum].id
  vim.api.nvim_win_set_cursor(M._win, { lnum, 0 })
end

local function toggle_expand()
  local node = current_line()
  if not node or not node.has_children then
    return
  end
  local eff = M._expanded[node.id]
  if eff == nil then
    eff = node.kind == "list"
  end
  M._expanded[node.id] = not eff
  M._cursor_id = node.id
  M.render()
end

local function help_lines()
  return {
    "awesome.nvim panel",
    "",
    "  <CR>  switch / jump",
    "  o     expand/collapse",
    "  /     search",
    "  a     add entry",
    "  e     edit entry",
    "  d     delete entry",
    "  m     move entry",
    "  s     sort section",
    "  L     lint list",
    "  K     check links",
    "  c     commit list",
    "  p     push list",
    "  R     refresh index",
    "  ?     this help",
    "  q     close",
  }
end

function M.show_help()
  local lines = help_lines()
  local width = 0
  for _, l in ipairs(lines) do
    width = math.max(width, #l)
  end
  local buf = vim.api.nvim_create_buf(false, true)
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
  vim.bo[buf].modifiable = false
  local opts = {
    relative = "editor",
    width = width + 4,
    height = #lines + 2,
    row = math.floor((vim.o.lines - #lines) / 2),
    col = math.floor((vim.o.columns - width) / 2),
    style = "minimal",
    border = "rounded",
  }
  local win = vim.api.nvim_open_win(buf, true, opts)
  vim.keymap.set("n", "q", function()
    vim.api.nvim_win_close(win, true)
  end, { buffer = buf })
  vim.keymap.set("n", "<Esc>", function()
    vim.api.nvim_win_close(win, true)
  end, { buffer = buf })
end

local function on_enter()
  local node = current_line()
  if not node then
    return
  end
  M._cursor_id = node.id
  require("awesome").switch(node.list_id, node.line)
end

local function setup_keymaps(buf)
  local map = vim.keymap.set
  map("n", "q", M.close, { buffer = buf, desc = "awesome: close panel" })
  map("n", "?", M.show_help, { buffer = buf, desc = "awesome: help" })
  map("n", "o", toggle_expand, { buffer = buf, desc = "awesome: expand/collapse" })
  map("n", "<CR>", on_enter, { buffer = buf, desc = "awesome: switch/jump" })
  map("n", "R", function()
    require("awesome").refresh()
  end, { buffer = buf, desc = "awesome: refresh index" })
  map("n", "/", function()
    require("awesome.picker").open()
  end, { buffer = buf, desc = "awesome: search" })
  for _, key in ipairs({ "a", "e", "d", "m", "s" }) do
    map("n", key, function()
      require("awesome.form").run(key, current_line())
    end, { buffer = buf })
  end
  map("n", "K", function()
    require("awesome.actions").run("links", current_line())
  end, { buffer = buf })
  map("n", "L", function()
    require("awesome.actions").run("lint", current_line())
  end, { buffer = buf })
  for _, key in ipairs({ "c", "p" }) do
    map("n", key, function()
      require("awesome.actions").run(key == "c" and "commit" or "push", current_line())
    end, { buffer = buf })
  end
end

function M.open()
  if M.is_open() then
    return
  end
  M.define_highlights()
  if not M._buf or not vim.api.nvim_buf_is_valid(M._buf) then
    M._buf = vim.api.nvim_create_buf(true, true)
    vim.api.nvim_buf_set_name(M._buf, "awesome://panel")
    vim.bo[M._buf].modifiable = false
    vim.bo[M._buf].bufhidden = "wipe"
    setup_keymaps(M._buf)
  end
  local cfg = require("awesome").config
  local side = cfg.panel.side == "right" and "botright" or "topleft"
  vim.cmd(side .. " " .. cfg.panel.width .. "vsplit")
  M._win = vim.api.nvim_get_current_win()
  vim.api.nvim_win_set_buf(M._win, M._buf)
  local wo = vim.wo[M._win]
  wo.number = false
  wo.relativenumber = false
  wo.signcolumn = "no"
  wo.winfixwidth = true
  wo.cursorline = true
  wo.wrap = false
  M.render()
end

function M.close()
  if M.is_open() then
    vim.api.nvim_win_close(M._win, true)
    M._win = nil
  end
end

function M.toggle()
  if M.is_open() then
    M.close()
  else
    M.open()
  end
end

function M.follow_active_list()
  if not M.is_open() then
    return
  end
  local cwd = vim.fn.getcwd(-1, 0)
  local idx = index.load()
  if not idx then
    return
  end
  for _, list in ipairs(idx.lists or {}) do
    if list.path and (cwd:sub(1, #list.path) == list.path or list.path:sub(1, #cwd) == cwd) then
      M._expanded["L:" .. list.id] = true
      M._cursor_id = "L:" .. list.id
      M.render()
      return
    end
  end
end

function M.setup_autocmds()
  if M._autocmds then
    return
  end
  M._autocmds = vim.api.nvim_create_augroup("awesome.panel", { clear = true })
  vim.api.nvim_create_autocmd("User", {
    group = M._autocmds,
    pattern = "AwesomeIndexUpdated",
    callback = function()
      vim.schedule(function()
        M.render()
      end)
    end,
  })
  vim.api.nvim_create_autocmd("BufWritePost", {
    group = M._autocmds,
    callback = function(ev)
      local idx = index.load()
      for _, list in ipairs(idx and idx.lists or {}) do
        if vim.api.nvim_buf_get_name(ev.buf) == list.path .. "/" .. list.readme then
          index.reindex_list(idx, require("awesome").resolve(list.id), list.title, list.readme)
          index.save(idx)
          vim.api.nvim_exec_autocmds("User", { pattern = "AwesomeIndexUpdated" })
          return
        end
      end
    end,
  })
  vim.api.nvim_create_autocmd({ "FocusGained", "WinEnter" }, {
    group = M._autocmds,
    callback = function()
      if M.current() then
        M.render()
      end
    end,
  })
  vim.api.nvim_create_autocmd("TabEnter", {
    group = M._autocmds,
    callback = function()
      vim.schedule(function()
        M.follow_active_list()
      end)
    end,
  })
end

return M
