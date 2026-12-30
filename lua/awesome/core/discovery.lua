local http = require("awesome.core.http")
local hip = require("awesome.core.hip")
local util = require("awesome.util")

local M = {}

local function token_github(provider)
  if http.transport then
    return nil
  end
  if vim.fn.executable("gh") == 1 then
    local ok, out = pcall(vim.fn.system, { "gh", "auth", "token" })
    if ok and vim.v.shell_error == 0 and vim.trim(out) ~= "" then
      return vim.trim(out)
    end
  end
  if provider.auth and provider.auth.env then
    return os.getenv(provider.auth.env)
  end
  return nil
end

local function token_env(provider)
  if provider.auth and provider.auth.env then
    return os.getenv(provider.auth.env)
  end
  return nil
end

local function matches(rule, repo)
  if repo.archived and not rule._include_archived then
    return false
  end
  if repo.fork and not rule._include_forks then
    return false
  end
  if rule.topics and #rule.topics > 0 then
    for _, t in ipairs(rule.topics) do
      for _, rt in ipairs(repo.topics or {}) do
        if rt == t then
          return true
        end
      end
    end
  end
  if rule.name_glob and hip.glob_match(rule.name_glob, repo.name) then
    return true
  end
  return false
end

local function next_link(headers)
  local link = headers["link"]
  if not link then
    return nil
  end
  return link:match('<([^>]+)>; rel="next"')
end

local function github_repos(provider, owner, rule)
  local api = provider.api_url or "https://api.github.com"
  local headers = { Accept = "application/vnd.github+json" }
  local token = token_github(provider)
  if token then
    headers["Authorization"] = "Bearer " .. token
  end
  local owner_info = http.get_json(api .. "/users/" .. owner, { headers = headers })
  local base = api
    .. (owner_info.type == "Organization" and "/orgs/" or "/users/")
    .. owner
    .. "/repos"
  local url = base .. "?per_page=100&page=1"
  local out = {}
  while url do
    local page, h = http.get_json(url, { headers = headers })
    for _, repo in ipairs(page) do
      table.insert(out, {
        name = repo.name,
        topics = repo.topics or {},
        archived = repo.archived == true,
        fork = repo.fork == true,
      })
    end
    url = next_link(h)
  end
  return out
end

local function forgejo_repos(provider, owner, rule)
  local base = provider.web_url .. "/api/v1/users/" .. owner .. "/repos"
  local headers = {}
  local token = token_env(provider)
  if token then
    headers["Authorization"] = "token " .. token
  end
  local out = {}
  local page = 1
  while true do
    local page_repos, h = http.get_json(base .. "?limit=50&page=" .. page, { headers = headers })
    for _, repo in ipairs(page_repos) do
      table.insert(out, {
        name = repo.name,
        topics = repo.topics or {},
        archived = repo.archived == true,
        fork = repo.fork == true,
      })
    end
    local total = tonumber(h["x-total-count"])
    if #page_repos < 50 or (total and #out >= total) then
      break
    end
    page = page + 1
  end
  return out
end

local function gitlab_repos(provider, owner, rule)
  local base = provider.web_url .. "/api/v4"
  local headers = {}
  local token = token_env(provider)
  if token then
    headers["PRIVATE-TOKEN"] = token
  end
  local function list(endpoint)
    local url = base .. endpoint .. "?per_page=100&page=1"
    local out = {}
    while url do
      local page_repos, h = http.get_json(url, { headers = headers })
      for _, repo in ipairs(page_repos) do
        table.insert(out, {
          name = repo.path,
          topics = repo.topics or {},
          archived = repo.archived == true,
          fork = false,
        })
      end
      local next = h["x-next-page"]
      if next and next ~= "" then
        url = base .. endpoint .. "?per_page=100&page=" .. next
      else
        url = nil
      end
    end
    return out
  end
  local ok, repos = pcall(list, "/users/" .. owner .. "/projects")
  if not ok then
    repos = list("/groups/" .. owner .. "/projects")
  end
  return repos
end

local clients = {
  github = github_repos,
  codeberg = forgejo_repos,
  gitlab = gitlab_repos,
}

function M.discover_rule(provider, rule)
  local client = clients[provider.type]
  if not client then
    util.error('discovery: unsupported provider type "' .. tostring(provider.type) .. '"')
  end
  rule._include_archived = provider.include_archived == true
  rule._include_forks = provider.include_forks ~= false
  local repos = client(provider, rule.owner, rule)
  local out = {}
  for _, repo in ipairs(repos) do
    if matches(rule, repo) then
      table.insert(
        out,
        { repo = provider.short .. ":" .. rule.owner .. "/" .. repo.name, source = "discovery" }
      )
    end
  end
  return out
end

function M.discover(rules, hip_cfg)
  local lists = {}
  local errors = {}
  for _, rule in ipairs(rules or {}) do
    local provider = hip.provider_for(hip_cfg, rule.provider)
    local ok, res = pcall(M.discover_rule, provider, rule)
    if ok then
      for _, entry in ipairs(res) do
        table.insert(lists, entry)
      end
    else
      table.insert(errors, tostring(res))
    end
  end
  return { lists = lists, errors = errors }
end

return M
