local yaml = require("awesome.core.yaml")
local repo_ref = require("awesome.core.repo_ref")
local config = require("awesome.core.config")
local util = require("awesome.util")

local M = {}

local list_keys = { repo = true, name = true, readme = true }
local discovery_keys = { provider = true, owner = true, topics = true, name_glob = true }

local function check_keys(tbl, allowed, prefix)
  for k in pairs(tbl) do
    if not allowed[k] then
      util.error('registry: unknown key "' .. prefix .. tostring(k) .. '"')
    end
  end
end

function M.validate(t, known_shorts)
  if type(t) ~= "table" then
    util.error("registry: expected a mapping")
  end
  check_keys(
    t,
    { version = true, refresh_interval = true, lists = true, discovery = true, exclude = true },
    ""
  )
  if t.version ~= 1 then
    util.error('registry: "version" must be 1, got ' .. vim.inspect(t.version))
  end
  if t.refresh_interval ~= nil and config.parse_duration(t.refresh_interval) == nil then
    util.error('registry: invalid "refresh_interval": ' .. vim.inspect(t.refresh_interval))
  end
  local lists = t.lists or {}
  if type(lists) ~= "table" then
    util.error('registry: "lists" must be a list')
  end
  for i, entry in ipairs(lists) do
    if type(entry) ~= "table" then
      util.error('registry: "lists[' .. i .. ']" must be a mapping')
    end
    check_keys(entry, list_keys, "lists[" .. i .. "].")
    local ok = pcall(repo_ref.parse, entry.repo)
    if not ok then
      util.error(
        'registry: "lists[' .. i .. '].repo" is not a valid repo ref: ' .. vim.inspect(entry.repo)
      )
    end
    if entry.name ~= nil and type(entry.name) ~= "string" then
      util.error('registry: "lists[' .. i .. '].name" must be a string')
    end
    if entry.readme ~= nil and type(entry.readme) ~= "string" then
      util.error('registry: "lists[' .. i .. '].readme" must be a string')
    end
  end
  local discovery = t.discovery or {}
  if type(discovery) ~= "table" then
    util.error('registry: "discovery" must be a list')
  end
  for i, entry in ipairs(discovery) do
    if type(entry) ~= "table" then
      util.error('registry: "discovery[' .. i .. ']" must be a mapping')
    end
    check_keys(entry, discovery_keys, "discovery[" .. i .. "].")
    if type(entry.provider) ~= "string" or not known_shorts[entry.provider] then
      util.error(
        'registry: "discovery['
          .. i
          .. '].provider" must be a known provider short, got '
          .. vim.inspect(entry.provider)
      )
    end
    if type(entry.owner) ~= "string" or entry.owner == "" then
      util.error('registry: "discovery[' .. i .. '].owner" must be a non-empty string')
    end
    if entry.topics ~= nil then
      if type(entry.topics) ~= "table" then
        util.error('registry: "discovery[' .. i .. '].topics" must be a list')
      end
      for j, topic in ipairs(entry.topics) do
        if type(topic) ~= "string" then
          util.error('registry: "discovery[' .. i .. "].topics[" .. j .. ']" must be a string')
        end
      end
    end
    if entry.name_glob ~= nil and type(entry.name_glob) ~= "string" then
      util.error('registry: "discovery[' .. i .. '].name_glob" must be a string')
    end
  end
  local exclude = t.exclude or {}
  if type(exclude) ~= "table" then
    util.error('registry: "exclude" must be a list')
  end
  for i, ref in ipairs(exclude) do
    local ok = pcall(repo_ref.parse, ref)
    if not ok then
      util.error('registry: "exclude[' .. i .. ']" is not a valid repo ref: ' .. vim.inspect(ref))
    end
  end
  t.lists = lists
  t.discovery = discovery
  t.exclude = exclude
  return t
end

function M.merge(explicit, discovered, exclude)
  local by_id = {}
  local order = {}
  local function add(entry)
    if not by_id[entry.repo] then
      table.insert(order, entry.repo)
    end
    by_id[entry.repo] = entry
  end
  for _, entry in ipairs(discovered or {}) do
    add(entry)
  end
  for _, entry in ipairs(explicit or {}) do
    add(entry)
  end
  local excluded = {}
  for _, ref in ipairs(exclude or {}) do
    excluded[ref] = true
  end
  local out = {}
  for _, id in ipairs(order) do
    if not excluded[id] then
      table.insert(out, by_id[id])
    end
  end
  table.sort(out, function(a, b)
    return a.repo < b.repo
  end)
  return out
end

local function git(args, cwd)
  local cmd = "git -C "
    .. vim.fn.shellescape(cwd)
    .. " -c user.email=awesome@localhost -c user.name=awesome "
    .. args
  local out = vim.fn.system(cmd)
  if vim.v.shell_error ~= 0 then
    util.error("git " .. args .. " failed in " .. cwd .. ": " .. vim.trim(out))
  end
  return out
end

function M.ensure_cloned(resolved)
  local path = resolved.path
  if vim.fn.isdirectory(path .. "/.git") == 1 then
    local status = git("status --porcelain", path)
    if vim.trim(status) == "" then
      git("pull --ff-only", path)
    end
    return path
  end
  vim.fn.mkdir(vim.fn.fnamemodify(path, ":h"), "p")
  local out = vim.fn.system(
    "git clone " .. vim.fn.shellescape(resolved.url) .. " " .. vim.fn.shellescape(path)
  )
  if vim.v.shell_error ~= 0 then
    util.error("cloning registry failed: " .. vim.trim(out))
  end
  return path
end

function M.load_file(path)
  local ok, parsed = pcall(yaml.parse_file, path)
  if not ok then
    util.error("parsing " .. path .. ": " .. parsed)
  end
  return parsed
end

return M
