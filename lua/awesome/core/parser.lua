local M = {}

local entry_pattern = "^%s*[-*]%s+%[([^%]]+)%]%(([^)]*)%)(.*)$"

function M.parse(text, default_title)
  local result = { title = default_title or "", sections = {} }
  local in_fence = false
  local fence_marker = nil
  local in_comment = false
  local skipping_toc = false
  local stack = {}

  local function current_section()
    return result.sections[#result.sections]
  end

  local function add_entry(line_no, line)
    local name, url, rest = line:match(entry_pattern)
    if not name then
      return
    end
    local desc = ""
    rest = rest:gsub("^%s*", "")
    if rest:sub(1, 1) == "-" then
      desc = rest:sub(2):gsub("^%s*", "")
    elseif rest:sub(1, 3) == "\226\128\148" then
      desc = rest:sub(4):gsub("^%s*", "")
    end
    local section = current_section()
    if not section then
      section = { title = "", level = 1, line = 1, parent = nil, entries = {} }
      table.insert(result.sections, section)
    end
    table.insert(section.entries, { name = name, url = url, desc = desc, line = line_no })
  end

  local lines = vim.split(text, "\n", { plain = true })
  for i, line in ipairs(lines) do
    if in_comment then
      if line:match("%-%->") then
        in_comment = false
      end
      goto continue
    end
    if line:match("^%s*<!--") then
      if not line:match("%-%->") then
        in_comment = true
      end
      goto continue
    end
    local fence = line:match("^%s*(```+)")
    if fence then
      if not in_fence then
        in_fence = true
        fence_marker = fence
      elseif #fence >= #fence_marker then
        in_fence = false
      end
      goto continue
    end
    if in_fence then
      goto continue
    end
    local hashes, title = line:match("^(#+)%s+(.-)%s*#*$")
    if hashes then
      if #hashes == 1 then
        if result.title == (default_title or "") and title:match("%S") then
          result.title = title
        end
        goto continue
      end
      local lower = title:lower()
      if lower == "contents" or lower == "table of contents" then
        skipping_toc = true
        goto continue
      end
      skipping_toc = false
      while #stack > 0 and result.sections[stack[#stack]].level >= #hashes do
        table.remove(stack)
      end
      local parent = stack[#stack]
      local section = { title = title, level = #hashes, line = i, parent = parent, entries = {} }
      table.insert(result.sections, section)
      table.insert(stack, #result.sections)
      goto continue
    end
    if line:match("^%s*[-*]%s+%[") and not skipping_toc then
      add_entry(i, line)
    end
    ::continue::
  end
  return result
end

return M
