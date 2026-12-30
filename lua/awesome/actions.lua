local index = require("awesome.core.index")
local util = require("awesome.util")
local M = {}

local function current(node)
  local idx = index.load() or {}
  if node then
    return index.find_list(idx, node.list_id)
  end
  local name = vim.api.nvim_buf_get_name(0)
  for _, list in ipairs(idx.lists or {}) do
    if name == list.path .. "/" .. list.readme or vim.fn.getcwd() == list.path then
      return list
    end
  end
end

function M.quickfix(title, items)
  vim.fn.setqflist({}, " ", { title = title, items = items })
  if #items > 0 then
    vim.cmd("copen")
  else
    util.notify(title .. " OK")
  end
end

function M.run(action, node)
  local list = current(node)
  if not list or not list.cloned then
    return util.notify("Select a cloned list")
  end
  local file = list.path .. "/" .. list.readme
  local buf = vim.fn.bufnr(file)
  local lines = buf > 0
      and vim.api.nvim_buf_is_loaded(buf)
      and vim.api.nvim_buf_get_lines(buf, 0, -1, false)
    or vim.fn.readfile(file)
  local config = require("awesome").config
  M[action](list, file, lines, config)
end
function M.links(list, file, lines, config)
  local entries = {}
  for _, s in ipairs(require("awesome.core.parser").parse(table.concat(lines, "\n")).sections) do
    vim.list_extend(entries, s.entries)
  end
  require("awesome.core.links").check(entries, config.link_check, function(i, total)
    vim.api.nvim_echo({ { "Links " .. i .. "/" .. total } }, false, {})
  end, function(errors)
    local items = {}
    for _, e in ipairs(errors) do
      table.insert(items, {
        filename = file,
        lnum = e.line,
        text = (e.status == 0 and "Timeout or connection error" or tostring(e.status))
          .. " "
          .. e.url,
      })
    end
    M.quickfix("Links " .. list.title, items)
  end)
end
function M.lint(list, file, lines, config)
  local items = {}
  for _, issue in ipairs(require("awesome.core.lint").check(lines, config.lint.disable)) do
    table.insert(
      items,
      { filename = file, lnum = issue.line, text = "[" .. issue.id .. "] " .. issue.message }
    )
  end
  M.quickfix("Lint " .. list.title, items)
end
return M
