local M = {}

local function strip_comment(line)
  local in_single = false
  local in_double = false
  for i = 1, #line do
    local c = line:sub(i, i)
    if c == "'" and not in_double then
      in_single = not in_single
    elseif c == '"' and not in_single then
      if not (i > 1 and line:sub(i - 1, i - 1) == "\\") then
        in_double = not in_double
      end
    elseif c == "#" and not in_single and not in_double then
      if i == 1 or line:sub(i - 1, i - 1):match("%s") then
        return line:sub(1, i - 1)
      end
    end
  end
  return line
end

local function parse_scalar(s)
  s = s:match("^%s*(.-)%s*$")
  if s == "" or s == "null" or s == "Null" or s == "NULL" then
    return nil
  end
  if s == "true" or s == "True" or s == "TRUE" then
    return true
  end
  if s == "false" or s == "False" or s == "FALSE" then
    return false
  end
  if s:match("^%d+$") then
    return tonumber(s)
  end
  if s:match("^-?%d+%.%d+$") then
    return tonumber(s)
  end
  if s:sub(1, 1) == '"' and s:sub(-1) == '"' and #s >= 2 then
    return (
      s:sub(2, -2):gsub("\\(.)", function(c)
        return ({ n = "\n", t = "\t", ["\\"] = "\\", ['"'] = '"' })[c] or c
      end)
    )
  end
  if s:sub(1, 1) == "'" and s:sub(-1) == "'" and #s >= 2 then
    return s:sub(2, -2):gsub("''", "'")
  end
  if s:sub(1, 1) == "[" then
    return M.parse_flow(s)
  end
  return s
end

function M.parse_flow(s)
  if s:sub(-1) ~= "]" then
    error("yaml: unclosed flow sequence: " .. s, 0)
  end
  local inner = s:sub(2, -2)
  local out = {}
  local cur = ""
  local depth = 0
  local in_single = false
  local in_double = false
  for i = 1, #inner do
    local c = inner:sub(i, i)
    if not in_single and not in_double and c == "," and depth == 0 then
      table.insert(out, parse_scalar(cur))
      cur = ""
    else
      if c == "'" and not in_double then
        in_single = not in_single
      elseif c == '"' and not in_single then
        in_double = not in_double
      elseif not in_single and not in_double then
        if c == "[" then
          depth = depth + 1
        elseif c == "]" then
          depth = depth - 1
        end
      end
      cur = cur .. c
    end
  end
  if cur:match("%S") then
    table.insert(out, parse_scalar(cur))
  end
  return out
end

local function indent_of(line)
  local n = 0
  for i = 1, #line do
    if line:sub(i, i) == " " then
      n = n + 1
    elseif line:sub(i, i) == "\t" then
      error("yaml: tab indentation is not supported", 0)
    else
      break
    end
  end
  return n
end

function M.parse(text)
  local lines = {}
  for line in (text .. "\n"):gmatch("(.-)\n") do
    local stripped = strip_comment(line):match("^%s*(.-)%s*$")
    if stripped ~= "" and stripped ~= "---" and not stripped:match("^%%YAML%s") then
      table.insert(lines, { indent = indent_of(line), text = stripped, raw = line })
    end
  end
  local pos = 1

  local parse_block, parse_seq, parse_map

  local function peek()
    return lines[pos]
  end

  parse_block = function(min_indent)
    local first = peek()
    if not first or first.indent < min_indent then
      return nil
    end
    if first.text:sub(1, 2) == "- " or first.text == "-" then
      return parse_seq(first.indent)
    end
    return parse_map(first.indent)
  end

  parse_seq = function(indent)
    local out = {}
    while true do
      local l = peek()
      if not l or l.indent ~= indent or not (l.text:sub(1, 2) == "- " or l.text == "-") then
        break
      end
      local rest = l.text == "-" and "" or l.text:sub(3)
      if rest == "" then
        pos = pos + 1
        local next_l = peek()
        if next_l and next_l.indent > indent then
          table.insert(out, parse_block(next_l.indent))
        else
          table.insert(out, nil)
        end
      elseif rest:match("^[%w_.-]+:%s") or rest:match("^[%w_.-]+:$") then
        local map_indent = indent + 2
        lines[pos] = { indent = map_indent, text = rest, raw = l.raw }
        table.insert(out, parse_map(map_indent))
      else
        pos = pos + 1
        table.insert(out, parse_scalar(rest))
      end
    end
    return out
  end

  parse_map = function(indent)
    local out = {}
    while true do
      local l = peek()
      if not l or l.indent ~= indent or l.text:sub(1, 2) == "- " or l.text == "-" then
        break
      end
      local key, ws, value = l.text:match("^([%w_.-]+):(%s*)(.-)$")
      if not key or (ws == "" and value ~= "") then
        error("yaml: expected 'key: value', got: " .. l.text, 0)
      end
      if out[key] ~= nil then
        error("yaml: duplicate key '" .. key .. "'", 0)
      end
      pos = pos + 1
      if value == "" then
        local next_l = peek()
        if
          next_l
          and (next_l.indent > indent or (next_l.indent == indent and next_l.text:match("^%- ")))
        then
          out[key] = parse_block(next_l.indent)
        else
          out[key] = nil
        end
      else
        out[key] = parse_scalar(value)
      end
    end
    return out
  end

  if #lines == 0 then
    return {}
  end
  local result = parse_block(lines[1].indent)
  if pos <= #lines then
    error("yaml: unexpected content at line: " .. lines[pos].raw, 0)
  end
  return result
end

function M.parse_file(path)
  local f = io.open(path, "r")
  if not f then
    error("yaml: cannot open " .. path, 0)
  end
  local content = f:read("*a")
  f:close()
  return M.parse(content)
end

return M
