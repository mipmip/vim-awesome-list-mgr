local util = require("awesome.util")

local M = {}

function M.parse(s)
  if type(s) ~= "string" then
    util.error("repo ref must be a string, got " .. type(s))
  end
  local short, owner, repo = s:match("^([%a%d]+):([%w_.-]+)/([%w_.-]+)$")
  if not short then
    util.error('invalid repo ref "' .. s .. '", expected "<short>:<owner>/<repo>"')
  end
  return { short = short, owner = owner, repo = repo, id = s }
end

function M.format(ref)
  return ref.short .. ":" .. ref.owner .. "/" .. ref.repo
end

return M
