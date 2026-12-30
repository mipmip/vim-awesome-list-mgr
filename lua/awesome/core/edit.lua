local M = {}

function M.format(entry, sample)
  if not entry.name:match("%S") or entry.name:find("[%]\r\n]") then
    return nil, "Invalid entry name"
  end
  if not entry.url:match("^https?://[^/%s)]+[^%s)]*$") then
    return nil, "Invalid URL"
  end
  sample = sample or ""
  local bullet = sample:match("^(%s*[-*]%s+)") or "- "
  local sep = sample:match("%)(%s+%S+%s+)") or " - "
  return bullet
    .. "["
    .. entry.name
    .. "]("
    .. entry.url
    .. ")"
    .. (entry.desc ~= "" and sep .. entry.desc or "")
end

function M.insert(lines, section, entry)
  local pos = section.line + 1
  local sample
  for _, e in ipairs(section.entries) do
    local line = lines[e.line]
    if line:match("^[-*]") then
      sample = sample or line
      if entry.name:lower() < e.name:lower() then
        pos = e.line
        break
      end
    end
    pos = e.line + 1
  end
  local text, err = M.format(entry, sample)
  if not text then
    return nil, err
  end
  table.insert(lines, pos, text)
  return pos
end

function M.replace(lines, old, entry)
  local text, err = M.format(entry, lines[old.line])
  if not text then
    return nil, err
  end
  lines[old.line] = text
  return old.line
end

function M.delete(lines, old)
  table.remove(lines, old.line)
  return old.line
end

return M
