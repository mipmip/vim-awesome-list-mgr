local edit = require("awesome.core.edit")
local index = require("awesome.core.index")
local util = require("awesome.util")
local M = {}

local function prompt(entry, done)
  local values = {}
  local keys = { "name", "url", "desc" }
  local function ask(i)
    local key = keys[i]
    if not key then
      return done(values)
    end
    vim.ui.input({ prompt = key .. ": ", default = entry and entry[key] or "" }, function(value)
      if value then
        values[key] = vim.trim(value)
        ask(i + 1)
      end
    end)
  end
  ask(1)
end

function M.run(key, node)
  if not node or not node.list_id then
    return
  end
  local list = index.find_list(index.load(), node.list_id)
  local section, entry
  for _, s in ipairs(list.sections) do
    if node.kind == "section" and s.line == node.line then
      section = s
    end
    for _, e in ipairs(s.entries) do
      if node.kind == "entry" and e.line == node.line then
        section, entry = s, e
      end
    end
  end
  if not section or (key ~= "a" and key ~= "s" and not entry) then
    return util.notify("Select a section or entry")
  end
  local function apply(transform, ...)
    local file = list.path .. "/" .. list.readme
    local buf = vim.fn.bufadd(file)
    vim.fn.bufload(buf)
    if vim.bo[buf].modified then
      return util.notify("Save the README first")
    end
    local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
    local parsed = require("awesome.core.parser").parse(table.concat(lines, "\n"))
    if not vim.deep_equal(parsed.sections, list.sections) then
      return util.notify("Refresh the index first")
    end
    local pos, err = transform(lines, ...)
    if not pos then
      return util.notify(err, vim.log.levels.WARN)
    end
    require("awesome").switch(list.id)
    vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
    vim.api.nvim_win_set_cursor(0, { math.min(pos, #lines), 0 })
  end
  if key == "s" then
    apply(edit.sort, section)
  elseif key == "m" then
    local targets = vim.tbl_filter(function(s)
      return s ~= section
    end, list.sections)
    vim.ui.select(targets, {
      prompt = "Move to section",
      format_item = function(s)
        return s.title
      end,
    }, function(target)
      if target then
        apply(edit.move, entry, target)
      end
    end)
  elseif key == "d" then
    vim.ui.select({ "No", "Yes" }, { prompt = "Delete " .. entry.name .. "?" }, function(answer)
      if answer == "Yes" then
        apply(edit.delete, entry)
      end
    end)
  elseif key == "a" then
    prompt(nil, function(values)
      apply(edit.insert, section, values)
    end)
  else
    prompt(entry, function(values)
      apply(edit.replace, entry, values)
    end)
  end
end

return M
