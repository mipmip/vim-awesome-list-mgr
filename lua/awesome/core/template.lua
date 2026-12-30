local M = {}

local fields = {
  BaseDir = true,
  Provider = true,
  Type = true,
  Short = true,
  Host = true,
  Owner = true,
  OwnerLower = true,
  Repo = true,
  RepoLower = true,
}

function M.render(tpl, data)
  local ok, err = pcall(function()
    tpl:gsub("{{.-}}", function(m)
      local field = m:match("^%{%{%s*%.([%w_]+)%s*%}%}$")
      if not field then
        error("unsupported template action: " .. m, 0)
      end
      if not fields[field] then
        error("unknown template field: " .. field, 0)
      end
      if data[field] == nil then
        error("missing value for template field: " .. field, 0)
      end
      return tostring(data[field])
    end)
  end)
  if not ok then
    error("template: " .. err, 0)
  end
  return (
    tpl:gsub("{{.-}}", function(m)
      local field = m:match("^%{%{%s*%.([%w_]+)%s*%}%}$")
      return tostring(data[field])
    end)
  )
end

return M
