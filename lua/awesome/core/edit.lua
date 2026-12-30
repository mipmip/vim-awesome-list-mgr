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

local function last_child(lines, n)
  local indent = #lines[n]:match("^%s*")
  while
    lines[n + 1]
    and lines[n + 1]:match("^%s+[-*]%s")
    and #lines[n + 1]:match("^%s*") > indent
  do
    n = n + 1
  end
  return n
end

function M.move(lines, entry, target)
  local first = entry.line
  local last = last_child(lines, first)
  local pos = target.line + 1
  for _, e in ipairs(target.entries) do
    if lines[e.line]:match("^[-*]") and entry.name:lower() < e.name:lower() then
      pos = e.line
      break
    end
    pos = last_child(lines, e.line) + 1
  end
  local block = {}
  local indent = #lines[first]:match("^%s*")
  for i = first, last do
    table.insert(block, table.remove(lines, first):sub(indent + 1))
  end
  if pos > last then
    pos = pos - #block
  end
  for i, line in ipairs(block) do
    table.insert(lines, pos + i - 1, line)
  end
  return pos
end

function M.sort(lines, section)
  local blocks, slots = {}, {}
  for _, e in ipairs(section.entries) do
    if lines[e.line]:match("^[-*]") then
      local last = last_child(lines, e.line)
      table.insert(slots, { first = e.line, last = last })
      table.insert(
        blocks,
        { name = e.name:lower(), line = e.line, text = vim.list_slice(lines, e.line, last) }
      )
    end
  end
  table.sort(blocks, function(a, b)
    return a.name < b.name or (a.name == b.name and a.line < b.line)
  end)
  for i = #slots, 1, -1 do
    local slot = slots[i]
    for _ = slot.first, slot.last do
      table.remove(lines, slot.first)
    end
    for j, line in ipairs(blocks[i].text) do
      table.insert(lines, slot.first + j - 1, line)
    end
  end
  return section.line
end

return M
