local parser = require("awesome.core.parser")
local vcs = require("awesome.core.vcs")
local util = require("awesome.util")

local M = { version = 1 }

function M.path()
  return vim.fn.stdpath("cache") .. "/awesome/index.json"
end

function M.load()
  local p = M.path()
  if vim.fn.filereadable(p) ~= 1 then
    return nil
  end
  local ok, data = pcall(vim.fn.json_decode, table.concat(vim.fn.readfile(p), "\n"))
  if
    not ok
    or type(data) ~= "table"
    or data.version ~= M.version
    or type(data.lists) ~= "table"
  then
    return nil
  end
  return data
end

function M.save(index)
  local p = M.path()
  vim.fn.mkdir(vim.fn.fnamemodify(p, ":h"), "p")
  index.version = M.version
  index.generated_at = os.date("!%Y-%m-%dT%H:%M:%SZ")
  local tmp = p .. ".tmp"
  vim.fn.writefile(vim.split(vim.fn.json_encode(index), "\n", { plain = true }), tmp)
  vim.fn.rename(tmp, p)
  return p
end

function M.build_list(resolved, name_override, readme_file)
  local readme = readme_file or "README.md"
  local list = {
    id = resolved.id,
    title = name_override or resolved.ref.repo,
    path = resolved.path,
    readme = readme,
    vcs = resolved.vcs,
    cloned = vcs.is_cloned(resolved.path),
    sections = {},
  }
  if list.cloned then
    local file = resolved.path .. "/" .. readme
    if vim.fn.filereadable(file) == 1 then
      local parsed = parser.parse(table.concat(vim.fn.readfile(file), "\n"), list.title)
      list.title = name_override or parsed.title
      list.sections = parsed.sections
    end
  end
  return list
end

function M.reindex_list(index, resolved, name_override, readme_file)
  local list = M.build_list(resolved, name_override, readme_file)
  local found = false
  for i, l in ipairs(index.lists) do
    if l.id == list.id then
      index.lists[i] = list
      found = true
    end
  end
  if not found then
    table.insert(index.lists, list)
  end
  table.sort(index.lists, function(a, b)
    return a.id < b.id
  end)
  return list
end

function M.flat_items(index)
  local out = {}
  for _, list in ipairs(index.lists or {}) do
    table.insert(out, {
      kind = "list",
      list_id = list.id,
      list_title = list.title,
      text = list.id .. " " .. list.title,
      path = list.path,
      line = 1,
    })
    for _, s in ipairs(list.sections or {}) do
      local path = s.title
      if s.parent and list.sections[s.parent] then
        path = list.sections[s.parent].title .. " > " .. s.title
      end
      table.insert(out, {
        kind = "section",
        list_id = list.id,
        list_title = list.title,
        section = path,
        text = list.title .. " / " .. path,
        path = list.path,
        line = s.line,
      })
      for _, e in ipairs(s.entries or {}) do
        table.insert(out, {
          kind = "entry",
          list_id = list.id,
          list_title = list.title,
          section = path,
          name = e.name,
          url = e.url,
          desc = e.desc,
          text = list.title .. " / " .. path .. " / " .. e.name .. " " .. (e.desc or ""),
          path = list.path,
          line = e.line,
        })
      end
    end
  end
  return out
end

function M.find_list(index, id)
  for _, l in ipairs(index.lists or {}) do
    if l.id == id then
      return l
    end
  end
  return nil
end

return M
