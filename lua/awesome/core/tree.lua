local M = {}

local function section_path(list, s)
  local path = s.title
  if s.parent and list.sections[s.parent] then
    path = list.sections[s.parent].title .. " > " .. s.title
  end
  return path
end

function M.build_lines(index, expanded, status_fn)
  local lines = {}
  local function is_expanded(id, default)
    if expanded[id] ~= nil then
      return expanded[id]
    end
    return default
  end
  for _, list in ipairs(index.lists or {}) do
    local id = "L:" .. list.id
    local marker = ""
    if status_fn then
      marker = status_fn(list) or ""
    end
    table.insert(lines, {
      id = id,
      kind = "list",
      depth = 0,
      label = list.title .. (marker ~= "" and ("  " .. marker) or ""),
      list_id = list.id,
      path = list.path,
      line = 1,
      has_children = true,
    })
    if is_expanded(id, true) then
      for _, s in ipairs(list.sections or {}) do
        local spath = section_path(list, s)
        local sid = "S:" .. list.id .. ":" .. spath
        local count = #(s.entries or {})
        table.insert(lines, {
          id = sid,
          kind = "section",
          depth = 1,
          label = spath .. "  (" .. count .. ")",
          list_id = list.id,
          path = list.path,
          line = s.line,
          has_children = count > 0,
        })
        if is_expanded(sid, false) then
          for _, e in ipairs(s.entries or {}) do
            table.insert(lines, {
              id = "E:" .. list.id .. ":" .. spath .. ":" .. e.line,
              kind = "entry",
              depth = 2,
              label = e.name .. (e.desc and (" - " .. e.desc) or ""),
              list_id = list.id,
              path = list.path,
              line = e.line,
              has_children = false,
            })
          end
        end
      end
    end
  end
  return lines
end

function M.find_line(lines, id)
  for i, l in ipairs(lines) do
    if l.id == id then
      return i
    end
  end
  return nil
end

function M.list_of_line(lines, lnum)
  local l = lines[lnum]
  if not l then
    return nil
  end
  if l.kind == "list" then
    return l
  end
  return { id = l.list_id, path = l.path }
end

return M
