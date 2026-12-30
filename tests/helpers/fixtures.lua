local M = {}

local function sh(cmd)
  local out = vim.fn.system(cmd)
  if vim.v.shell_error ~= 0 then
    error("fixtures: command failed: " .. cmd .. "\n" .. out)
  end
  return out
end

local function git(args, cwd)
  return sh(
    "git -C "
      .. vim.fn.shellescape(cwd)
      .. " -c user.email=test@example.com -c user.name=Test -c init.defaultBranch=main "
      .. args
  )
end

M.default_readme = table.concat({
  "# Awesome Fixture",
  "",
  "A fixture awesome list.",
  "",
  "## Contents",
  "",
  "- [Tools](#tools)",
  "- [Libraries](#libraries)",
  "- [Resources](#resources)",
  "",
  "## Tools",
  "",
  "- [nixfmt](https://github.com/nix-community/nixfmt) - Formatter for Nix.",
  "- [alejandra](https://github.com/kamadorueda/alejandra) - Another formatter.",
  "- [statix](https://github.com/nerdypepper/statix) - Linter.",
  "",
  "## Libraries",
  "",
  "- [flake-parts](https://github.com/hercules-ci/flake-parts) - Flake framework.",
  "  - [nested](https://example.com/nested) - Nested bullet entry.",
  "- [home-manager](https://github.com/nix-community/home-manager) - Home config.",
  "",
  "## Resources",
  "",
  "- [Awesome Nix](https://github.com/nix-community/awesome-nix) - Curated list.",
  "",
  "```markdown",
  "- [Not An Entry](https://example.com/nope) - Inside a code block.",
  "```",
  "",
}, "\n") .. "\n"

M.default_registry_yaml = table.concat({
  "version: 1",
  "refresh_interval: 24h",
  "lists:",
  "  - repo: gh:mipmip/awesome-nix",
  "discovery: []",
  "exclude: []",
  "",
}, "\n")

M.default_hip_config = function(env)
  return table.concat({
    "base_dir: " .. env.home,
    'clone_pattern_tpl: "{{.BaseDir}}/{{.Short}}.{{.OwnerLower}}/{{.Repo}}"',
    "",
    "providers:",
    "  - name: github-mipmip",
    "    type: github",
    "    short: gh",
    "    username: mipmip",
    "    web_url: https://github.com",
    "    clone_protocol: https",
    "  - name: codeberg-mipmip",
    "    type: codeberg",
    "    short: cb",
    "    username: mipmip",
    "    web_url: https://codeberg.org",
    "    clone_protocol: https",
    "  - name: gitlab-mipmip",
    "    type: gitlab",
    "    short: gl",
    "    username: mipmip",
    "    web_url: https://gitlab.com",
    "    clone_protocol: https",
    "",
  }, "\n")
end

function M.make_env()
  local root = vim.fn.tempname()
  vim.fn.mkdir(root, "p")
  local env = {
    root = root,
    home = root .. "/home",
    xdg = root .. "/xdg",
    remotes = root .. "/remotes",
  }
  vim.fn.mkdir(env.home, "p")
  vim.fn.mkdir(env.xdg .. "/config", "p")
  vim.fn.mkdir(env.xdg .. "/data", "p")
  vim.fn.mkdir(env.xdg .. "/state", "p")
  vim.fn.mkdir(env.xdg .. "/cache", "p")
  vim.fn.mkdir(env.remotes, "p")
  env.hip_config = env.xdg .. "/config/hip/config.yaml"
  vim.fn.mkdir(env.xdg .. "/config/hip", "p")
  vim.fn.writefile(vim.split(M.default_hip_config(env), "\n"), env.hip_config)
  env.cleanup = function()
    vim.fn.delete(root, "rf")
  end
  return env
end

function M.make_list_remote(env, name, files)
  files = files or { ["README.md"] = M.default_readme }
  local work = env.root .. "/work-" .. name
  vim.fn.mkdir(work, "p")
  git("init", work)
  for path, content in pairs(files) do
    local full = work .. "/" .. path
    vim.fn.mkdir(vim.fn.fnamemodify(full, ":h"), "p")
    vim.fn.writefile(vim.split(content, "\n"), full)
  end
  git("add -A", work)
  git("commit -m init", work)
  local bare = env.remotes .. "/" .. name .. ".git"
  sh("git -c init.defaultBranch=main init --bare -q " .. vim.fn.shellescape(bare))
  sh("git -C " .. vim.fn.shellescape(bare) .. " symbolic-ref HEAD refs/heads/main")
  git("remote add origin " .. vim.fn.shellescape(bare), work)
  git("push -q origin main", work)
  return bare
end

function M.make_registry(env, registry_yaml)
  return M.make_list_remote(env, "awesome-registry", {
    ["registry.yaml"] = registry_yaml or M.default_registry_yaml,
    ["README.md"] = "# Awesome Registry\n\nCentral registry of awesome lists.\n",
  })
end

function M.start_child(child, env, setup_opts)
  local saved = {}
  local vars = {
    HOME = env.home,
    XDG_CONFIG_HOME = env.xdg .. "/config",
    XDG_DATA_HOME = env.xdg .. "/data",
    XDG_STATE_HOME = env.xdg .. "/state",
    XDG_CACHE_HOME = env.xdg .. "/cache",
    GIT_CONFIG_NOSYSTEM = "1",
    JJ_USER = "Test",
    JJ_EMAIL = "test@example.com",
    GIT_AUTHOR_NAME = "Test",
    GIT_AUTHOR_EMAIL = "test@example.com",
    GIT_COMMITTER_NAME = "Test",
    GIT_COMMITTER_EMAIL = "test@example.com",
  }
  for k, v in pairs(vars) do
    saved[k] = vim.env[k] or false
    vim.env[k] = v
  end
  child.restart({ "--noplugin", "-u", "tests/minimal_init.lua" })
  child.lua([[require("awesome.core.http").transport=require("helpers.fixtures").canned({})]])
  local opts = vim.tbl_deep_extend("force", {
    registry = "gh:mipmip/awesome-registry",
    clone_url_template = "file://" .. env.remotes .. "/{repo}.git",
  }, setup_opts or {})
  child.lua("require('awesome').setup(" .. vim.inspect(opts) .. ")")
  child.lua("require('awesome').init()")
  return saved
end

function M.stop_child(child, saved)
  child.stop()
  for k, v in pairs(saved or {}) do
    vim.env[k] = v or nil
  end
end

function M.start_http_server()
  local port = nil
  local job = vim.fn.jobstart({ "python3", "tests/helpers/http_server.py" }, {
    on_stdout = function(_, data)
      for _, line in ipairs(data) do
        local p = line:match("^PORT (%d+)")
        if p then
          port = tonumber(p)
        end
      end
    end,
  })
  if job <= 0 then
    error("fixtures: could not start http server")
  end
  local deadline = vim.loop.now() + 5000
  while port == nil and vim.loop.now() < deadline do
    vim.wait(50)
  end
  if port == nil then
    vim.fn.jobstop(job)
    error("fixtures: http server did not report a port")
  end
  local url = "http://127.0.0.1:" .. port
  local ok = false
  deadline = vim.loop.now() + 5000
  while not ok and vim.loop.now() < deadline do
    ok = vim.fn.system("curl -s -o /dev/null " .. url .. "/ok") == "" and vim.v.shell_error == 0
    if not ok then
      vim.wait(50)
    end
  end
  if not ok then
    vim.fn.jobstop(job)
    error("fixtures: http server did not answer on " .. url)
  end
  return {
    url = url,
    stop = function()
      vim.fn.jobstop(job)
    end,
  }
end

function M.canned(responses)
  return {
    request = function(method, url, _opts)
      local r = responses[method .. " " .. url]
      if not r then
        error("canned: no response for " .. method .. " " .. url)
      end
      return r
    end,
  }
end

return M
