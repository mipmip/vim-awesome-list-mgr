local fuzzy = require("awesome.core.fuzzy")
local index = require("awesome.core.index")
local util = require("awesome.util")

local M = {
  _win = nil,
  _buf = nil,
  _ns = vim.api.nvim_create_namespace("awesome.picker"),
  _items = {},
  _results = {},
  _sel = 1,
  _query = "",
}

local KIND_ICON = { list = "L", section = "S", entry = "E" }

function M.define_highlights()
  vim.api.nvim_set_hl(0, "AwesomePickerMatch", { link = "Search", default = true })
  vim.api.nvim_set_hl(0, "AwesomePickerSel", { link = "CursorLine", default = true })
end

function M.is_open()
  return M._win ~= nil and vim.api.nvim_win_is_valid(M._win)
end

local function result_label(item)
  if item.kind == "list" then
    return item.text
  end
  if item.kind == "section" then
    return item.text
  end
  return item.text
end

local function refresh_results()
  local limit = 100
  M._results = fuzzy.rank_pos(M._query, M._items, function(it)
    return it.text
  end, limit)
  if #M._results == 0 and #M._items == 0 then
    M._results = {
      {
        item = { kind = "empty", text = "no lists indexed yet - :Awesome refresh" },
        positions = {},
      },
    }
  end
  M._sel = math.min(M._sel, math.max(1, #M._results))
  M.render()
end

function M.render()
  if not M.is_open() or M._rendering then
    return
  end
  M._rendering = true
  local buf = M._buf
  vim.bo[buf].modifiable = true
  local lines = { "> " .. M._query }
  for _, r in ipairs(M._results) do
    local icon = KIND_ICON[r.item.kind] or "?"
    table.insert(lines, "  [" .. icon .. "] " .. result_label(r.item))
  end
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
  vim.api.nvim_buf_clear_namespace(buf, M._ns, 0, -1)
  for i, r in ipairs(M._results) do
    local lnum = i + 1
    for _, p in ipairs(r.positions) do
      local col = tonumber(p) + 6
      vim.api.nvim_buf_set_extmark(buf, M._ns, lnum - 1, col, {
        end_col = col + 1,
        hl_group = "AwesomePickerMatch",
      })
    end
    if i == M._sel then
      vim.api.nvim_buf_set_extmark(buf, M._ns, lnum - 1, 0, {
        end_col = #lines[lnum],
        hl_group = "AwesomePickerSel",
      })
    end
  end
  vim.api.nvim_buf_set_extmark(buf, M._ns, 0, 0, { end_col = 2, hl_group = "AwesomePickerMatch" })
  vim.api.nvim_win_set_cursor(M._win, { 1, #M._query + 2 })
  M._rendering = false
end

local function move(delta)
  if #M._results == 0 then
    return
  end
  M._sel = ((M._sel - 1 + delta) % #M._results) + 1
  M.render()
end

local function select()
  local r = M._results[M._sel]
  if not r or r.item.kind == "empty" then
    return
  end
  M.close()
  local awesome = require("awesome")
  if awesome.switch then
    awesome.switch(r.item.list_id, r.item.line)
  else
    util.notify("switch is not available yet", vim.log.levels.WARN)
  end
end

function M.close()
  if M.is_open() then
    vim.api.nvim_win_close(M._win, true)
    M._win = nil
  end
end

function M.open(query)
  if M.is_open() then
    M.close()
  end
  M.define_highlights()
  M._items = index.flat_items(index.load() or { lists = {} })
  M._query = query or ""
  M._sel = 1
  if not M._buf or not vim.api.nvim_buf_is_valid(M._buf) then
    M._buf = vim.api.nvim_create_buf(false, true)
    vim.api.nvim_buf_set_name(M._buf, "awesome://picker")
  end
  local width = math.min(vim.o.columns - 4, 80)
  local height = math.min(vim.o.lines - 4, 20)
  M._win = vim.api.nvim_open_win(M._buf, true, {
    relative = "editor",
    width = width,
    height = height,
    row = math.floor((vim.o.lines - height) / 2),
    col = math.floor((vim.o.columns - width) / 2),
    style = "minimal",
    border = "rounded",
    title = " awesome search ",
    title_pos = "center",
  })
  vim.wo[M._win].wrap = false
  local buf = M._buf
  local map = vim.keymap.set
  local opts = { buffer = buf }
  map("i", "<C-n>", function()
    move(1)
  end, opts)
  map("i", "<C-p>", function()
    move(-1)
  end, opts)
  map("i", "<Down>", function()
    move(1)
  end, opts)
  map("i", "<Up>", function()
    move(-1)
  end, opts)
  map("i", "<CR>", select, opts)
  map("i", "<Esc>", M.close, opts)
  map("n", "<Esc>", M.close, opts)
  map("n", "q", M.close, opts)
  map("n", "<C-n>", function()
    move(1)
  end, opts)
  map("n", "<C-p>", function()
    move(-1)
  end, opts)
  map("n", "<CR>", select, opts)
  vim.api.nvim_create_autocmd({ "TextChangedI", "TextChangedP" }, {
    buffer = buf,
    callback = function()
      local line = vim.api.nvim_buf_get_lines(buf, 0, 1, false)[1] or ""
      M._query = line:gsub("^>%s?", "")
      refresh_results()
    end,
  })
  refresh_results()
  vim.cmd("startinsert!")
end

return M
