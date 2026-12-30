local util = require("awesome.util")

local M = {}

M.defaults = {
  registry = "gh:mipmip/awesome-registry",
  registry_file = "registry.yaml",
  hip_config = nil,
  refresh_interval = "24h",
  auto_clone = true,
  max_jobs = 4,
  clone_url_template = nil,
  panel = {
    side = "left",
    width = 40,
  },
  link_check = {
    timeout = 10,
    concurrency = 8,
  },
  lint = {
    disable = {},
  },
}

local function type_name(v)
  if v == nil then
    return "nil"
  end
  return type(v)
end

local leaf_validators = {
  registry = function(v)
    return type(v) == "string" and v:match("^[%a%d]+:[%w_.-]+/[%w_.-]+$") ~= nil,
      "expected '<short>:<owner>/<repo>', got " .. vim.inspect(v)
  end,
  registry_file = function(v)
    return type(v) == "string" and #v > 0, "expected a non-empty string"
  end,
  hip_config = function(v)
    return v == nil or (type(v) == "string" and #v > 0), "expected a path string or nil"
  end,
  refresh_interval = function(v)
    return type(v) == "string" and M.parse_duration(v) ~= nil,
      "expected a duration like '30m', '6h' or '1d'"
  end,
  auto_clone = function(v)
    return type(v) == "boolean", "expected boolean, got " .. type_name(v)
  end,
  max_jobs = function(v)
    return type(v) == "number" and v >= 1 and v <= 32 and v % 1 == 0,
      "expected an integer between 1 and 32, got " .. vim.inspect(v)
  end,
  clone_url_template = function(v)
    return v == nil or (type(v) == "string" and #v > 0), "expected a string or nil"
  end,
  ["panel.side"] = function(v)
    return v == "left" or v == "right", "expected 'left' or 'right', got " .. vim.inspect(v)
  end,
  ["panel.width"] = function(v)
    return type(v) == "number" and v >= 10 and v <= 200 and v % 1 == 0,
      "expected an integer between 10 and 200, got " .. vim.inspect(v)
  end,
  ["link_check.timeout"] = function(v)
    return type(v) == "number" and v > 0, "expected a positive number, got " .. vim.inspect(v)
  end,
  ["link_check.concurrency"] = function(v)
    return type(v) == "number" and v >= 1 and v % 1 == 0,
      "expected a positive integer, got " .. vim.inspect(v)
  end,
  ["lint.disable"] = function(v)
    if type(v) ~= "table" then
      return false, "expected a list of rule ids, got " .. type_name(v)
    end
    for _, id in ipairs(v) do
      if type(id) ~= "string" then
        return false, "expected a list of rule ids, got " .. vim.inspect(v)
      end
    end
    return true
  end,
}

local section_keys = {
  panel = true,
  link_check = true,
  lint = true,
}

function M.parse_duration(s)
  if type(s) ~= "string" then
    return nil
  end
  local n, unit = s:match("^(%d+)%s*([smhdSMHD])$")
  if not n then
    return nil
  end
  local mult = { s = 1, m = 60, h = 3600, d = 86400 }
  return tonumber(n) * mult[unit:lower()]
end

local function merge(dst, src)
  for k, v in pairs(src) do
    if type(v) == "table" and type(dst[k]) == "table" then
      merge(dst[k], v)
    else
      dst[k] = v
    end
  end
  return dst
end

local function walk(opts, prefix)
  for k, v in pairs(opts) do
    local key = prefix == "" and tostring(k) or prefix .. "." .. tostring(k)
    if type(v) == "table" then
      local validator = leaf_validators[key]
      if validator then
        local ok, msg = validator(v)
        if not ok then
          util.error('invalid option "' .. key .. '": ' .. msg)
        end
      elseif prefix == "" and not section_keys[k] then
        util.error('unknown option "' .. key .. '"')
      else
        walk(v, key)
      end
    else
      local validator = leaf_validators[key]
      if not validator then
        util.error('unknown option "' .. key .. '"')
      end
      local ok, msg = validator(v)
      if not ok then
        util.error('invalid option "' .. key .. '": ' .. msg)
      end
    end
  end
end

function M.setup(opts)
  opts = opts or {}
  if type(opts) ~= "table" then
    util.error("setup() expects a table, got " .. type_name(opts))
  end
  walk(opts, "")
  local merged = merge(vim.deepcopy(M.defaults), opts)
  merged.refresh_interval_seconds = M.parse_duration(merged.refresh_interval)
  return merged
end

return M
