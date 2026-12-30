local parser = require("awesome.core.parser")
local M = {}

function M.check(lines, disable)
  local issues, disabled, seen, entries = {}, {}, {}, {}
  for _, id in ipairs(disable or {}) do
    disabled[id] = true
  end
  local function report(id, line, msg)
    if not disabled[id] then
      table.insert(issues, { id = id, line = line, message = msg })
    end
  end
  local parsed = parser.parse(table.concat(lines, "\n"))
  for _, section in ipairs(parsed.sections) do
    local previous = ""
    for _, e in ipairs(section.entries) do
      entries[e.line] = true
      if not e.url:match("^https?://%S+$") or not e.name:match("%S") or e.desc == "" then
        report("format", e.line, "Expected [Name](URL) - Description.")
      else
        if e.desc:match("^%l") then
          report("capital", e.line, "Capitalize description")
        end
        if not e.desc:match("%.%s*$") then
          report("period", e.line, "End description with a period")
        end
      end
      if seen[e.url] then
        report("duplicate", e.line, "URL also on line " .. seen[e.url])
      end
      seen[e.url] = e.line
      if lines[e.line]:match("^[-*]") then
        if previous > e.name:lower() then
          report("order", e.line, "Entry out of order")
        end
        previous = e.name:lower()
      end
    end
  end
  local headings, toc = {}, {}
  local level, in_toc, toc_line, fence, comment = 0, false, nil, nil, false
  for i, line in ipairs(lines) do
    local marker = line:match("^%s*(```+)")
    if comment or line:match("^%s*<!%-%-") then
      comment = not line:find("-->", 1, true)
    elseif marker then
      if not fence then
        fence = #marker
      elseif #marker >= fence then
        fence = nil
      end
    elseif not fence then
      local hashes, title = line:match("^(#+)%s+(.-)%s*#*$")
      if hashes then
        if #hashes > level + 1 then
          report("heading", i, "Skipped heading level")
        end
        level = #hashes
        in_toc = title:lower() == "contents" or title:lower() == "table of contents"
        if in_toc then
          toc_line = i
        elseif level > 1 then
          table.insert(headings, title)
        end
      elseif line:match("^%s*[-*]%s+") then
        if in_toc then
          local label, anchor = line:match("%[([^%]]+)%]%(#([^%)]+)%)")
          if label and anchor == label:lower():gsub("[^%w%s_-]", ""):gsub("%s", "-") then
            table.insert(toc, label)
          else
            report("toc", i, "Invalid contents link")
          end
        elseif not entries[i] then
          report("format", i, "Malformed entry")
        end
      end
    end
  end
  if toc_line and not vim.deep_equal(headings, toc) then
    report("toc", toc_line, "Contents do not match headings")
  end
  table.sort(issues, function(a, b)
    return a.line < b.line
  end)
  return issues
end
return M
