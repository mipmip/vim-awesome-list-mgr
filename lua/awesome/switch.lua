local vcs = require("awesome.core.vcs")
local util = require("awesome.util")

local M = {}

local function open_readme(resolved, line)
  local index = require("awesome.core.index")
  local list = index.find_list(index.load() or {}, resolved.id)
  local file = resolved.path .. "/" .. (list and list.readme or "README.md")
  if vim.api.nvim_buf_get_name(0) ~= file then
    vim.cmd("edit " .. vim.fn.fnameescape(file))
  end
  if line then
    vim.api.nvim_win_set_cursor(0, { line, 0 })
  end
end

function M.switch(id, line)
  if not id or id == "" then
    util.error("usage: :Awesome switch <list-id>")
  end
  local awesome = require("awesome")
  local ok, resolved = pcall(awesome.resolve, id)
  if not ok then
    util.error("cannot resolve " .. id .. ": " .. tostring(resolved))
  end
  if not vcs.is_cloned(resolved.path) then
    util.notify("cloning " .. id .. "...")
    vcs.clone(resolved)
    local index = require("awesome.core.index")
    local idx = index.load()
    local list = idx and index.find_list(idx, id)
    if list then
      index.reindex_list(idx, resolved, list.title, list.readme)
      index.save(idx)
      vim.api.nvim_exec_autocmds("User", { pattern = "AwesomeIndexUpdated" })
    end
  end
  for _, tab in ipairs(vim.api.nvim_list_tabpages()) do
    if vim.fn.getcwd(-1, vim.api.nvim_tabpage_get_number(tab)) == resolved.path then
      vim.api.nvim_set_current_tabpage(tab)
      open_readme(resolved, line)
      return
    end
  end
  vim.cmd("tabnew")
  vim.cmd("tcd " .. vim.fn.fnameescape(resolved.path))
  open_readme(resolved, line)
end

return M
