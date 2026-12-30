local yaml = require("awesome.core.yaml")
local template = require("awesome.core.template")
local repo_ref = require("awesome.core.repo_ref")
local util = require("awesome.util")

local M = {}

M.default_clone_pattern_tpl = "{{.BaseDir}}/{{.Short}}.{{.OwnerLower}}/{{.Repo}}"

local function expand_home(path)
  if path == "~" then
    return os.getenv("HOME")
  end
  if path:sub(1, 2) == "~/" then
    return os.getenv("HOME") .. path:sub(2)
  end
  return path
end

local function clean(path)
  local parts = {}
  for part in path:gmatch("[^/]+") do
    if part == ".." then
      table.remove(parts)
    elseif part ~= "." then
      table.insert(parts, part)
    end
  end
  local prefix = path:sub(1, 1) == "/" and "/" or ""
  return prefix .. table.concat(parts, "/")
end

local function within_base(base, target)
  if target == base then
    return true
  end
  return target:sub(1, #base + 1) == base .. "/"
end

local function host_of(web_url)
  return (web_url:gsub("^%a+://", ""):gsub("/.*$", ""))
end

local function glob_to_pattern(glob)
  local out = "^"
  for c in glob:gmatch(".") do
    if c == "*" then
      out = out .. ".*"
    elseif c == "?" then
      out = out .. "."
    else
      out = out .. c:gsub("%W", "%%%0")
    end
  end
  return out .. "$"
end

function M.glob_match(glob, s)
  return s:match(glob_to_pattern(glob)) ~= nil
end

function M.config_candidates(cfg_opts)
  local candidates = {}
  if cfg_opts and cfg_opts.hip_config then
    table.insert(candidates, cfg_opts.hip_config)
  end
  local xdg = os.getenv("XDG_CONFIG_HOME")
  if xdg and xdg ~= "" then
    table.insert(candidates, xdg .. "/hip/config.yaml")
  end
  table.insert(candidates, os.getenv("HOME") .. "/.config/hip/config.yaml")
  return candidates
end

function M.load(cfg_opts)
  local candidates = M.config_candidates(cfg_opts)
  for _, path in ipairs(candidates) do
    local f = io.open(path, "r")
    if f then
      f:close()
      local ok, parsed = pcall(yaml.parse_file, path)
      if not ok then
        util.error("parsing hip config " .. path .. ": " .. parsed)
      end
      if type(parsed) ~= "table" then
        util.error("hip config " .. path .. " is not a mapping")
      end
      parsed._path = path
      return M.normalize(parsed)
    end
  end
  util.error("no hip config found, searched: " .. table.concat(candidates, ", "))
end

function M.normalize(cfg)
  if type(cfg.base_dir) ~= "string" or cfg.base_dir == "" then
    util.error("hip config: base_dir is missing or not a string")
  end
  cfg.base_dir = clean(expand_home(cfg.base_dir))
  if type(cfg.providers) ~= "table" then
    util.error("hip config: providers is missing or not a list")
  end
  for _, p in ipairs(cfg.providers) do
    if type(p.short) ~= "string" or p.short == "" then
      util.error("hip config: a provider is missing 'short'")
    end
    if type(p.type) ~= "string" then
      util.error("hip config: provider '" .. p.short .. "' is missing 'type'")
    end
    if p.type ~= "tangled" or p.web_url then
      if type(p.web_url) ~= "string" then
        util.error("hip config: provider '" .. p.short .. "' is missing 'web_url'")
      end
      p.host = host_of(p.web_url)
      p.clone_protocol = p.clone_protocol or "https"
    end
  end
  return cfg
end

function M.provider_for(cfg, short)
  for _, p in ipairs(cfg.providers) do
    if p.short == short then
      if not p.host then
        util.error("missing web_url for " .. short)
      end
      return p
    end
  end
  local known = {}
  for _, p in ipairs(cfg.providers) do
    table.insert(known, p.short)
  end
  table.sort(known)
  util.error('unknown provider short "' .. short .. '", known: ' .. table.concat(known, ", "))
end

function M.template_for(cfg, provider)
  if provider.clone_pattern_tpl and provider.clone_pattern_tpl ~= "" then
    return provider.clone_pattern_tpl
  end
  if cfg.clone_pattern_tpl and cfg.clone_pattern_tpl ~= "" then
    return cfg.clone_pattern_tpl
  end
  return M.default_clone_pattern_tpl
end

function M.render_path(cfg, provider, ref)
  local data = {
    BaseDir = cfg.base_dir,
    Provider = provider.name or provider.short,
    Type = provider.type,
    Short = provider.short,
    Host = provider.host,
    Owner = ref.owner,
    OwnerLower = ref.owner:lower(),
    Repo = ref.repo,
    RepoLower = ref.repo:lower(),
  }
  local ok, rendered = pcall(template.render, M.template_for(cfg, provider), data)
  if not ok then
    util.error("rendering clone path for " .. ref.id .. ": " .. rendered)
  end
  local path = clean(expand_home(rendered))
  if path:sub(1, 1) ~= "/" then
    path = clean(os.getenv("PWD") .. "/" .. path)
  end
  if not within_base(cfg.base_dir, path) then
    util.error('clone path "' .. path .. '" escapes base_dir "' .. cfg.base_dir .. '"')
  end
  return path
end

function M.vcs_for(cfg, provider, ref)
  local key = ref.owner .. "/" .. ref.repo
  for _, rule in ipairs(provider.vcs_rules or {}) do
    if type(rule.match) == "string" and M.glob_match(rule.match, key) then
      return rule.vcs
    end
  end
  if provider.clone_vcs then
    return provider.clone_vcs
  end
  if cfg.clone_vcs then
    return cfg.clone_vcs
  end
  return "git"
end

function M.clone_url(cfg, provider, ref, url_template)
  if url_template and url_template ~= "" then
    return (
      url_template
        :gsub("{short}", provider.short)
        :gsub("{owner}", ref.owner)
        :gsub("{repo}", ref.repo)
        :gsub("{host}", provider.host)
    )
  end
  if provider.clone_protocol == "ssh" then
    return "git@" .. provider.host .. ":" .. ref.owner .. "/" .. ref.repo .. ".git"
  end
  return "https://" .. provider.host .. "/" .. ref.owner .. "/" .. ref.repo .. ".git"
end

function M.resolve(cfg, ref_str, opts)
  local ref = repo_ref.parse(ref_str)
  local provider = M.provider_for(cfg, ref.short)
  return {
    id = ref.id,
    ref = ref,
    provider = provider,
    path = M.render_path(cfg, provider, ref),
    url = M.clone_url(cfg, provider, ref, opts and opts.clone_url_template or nil),
    vcs = M.vcs_for(cfg, provider, ref),
  }
end

return M
