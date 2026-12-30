local discovery = require("awesome.core.discovery")
local http = require("awesome.core.http")
local fixtures = require("helpers.fixtures")

local T = MiniTest.new_set()

local function with_canned(responses, fn)
  http.transport = fixtures.canned(responses)
  local ok, err = pcall(fn)
  http.transport = nil
  if not ok then
    error(err)
  end
end

local gh_provider = {
  name = "github-mipmip",
  type = "github",
  short = "gh",
  host = "github.com",
  web_url = "https://github.com",
  api_url = "https://api.github.com",
  include_forks = true,
  include_archived = false,
  auth = { env = "HIP_GITHUB_TOKEN" },
}

local cb_provider = {
  name = "codeberg",
  type = "codeberg",
  short = "cb",
  host = "codeberg.org",
  web_url = "https://codeberg.org",
  auth = { env = "HIP_CODEBERG_TOKEN" },
}

local gl_provider = {
  name = "gitlab",
  type = "gitlab",
  short = "gl",
  host = "gitlab.com",
  web_url = "https://gitlab.com",
  auth = { env = "HIP_GITLAB_TOKEN" },
}

local function repo(name, topics, opts)
  return vim.tbl_extend(
    "force",
    { name = name, topics = topics or {}, archived = false, fork = false },
    opts or {}
  )
end

T["github: pagination via Link header, topic match"] = function()
  with_canned({
    ["GET https://api.github.com/users/mipmip"] = {
      status = 200,
      body = vim.fn.json_encode({ type = "User" }),
      headers = {},
    },
    ["GET https://api.github.com/users/mipmip/repos?per_page=100&page=1"] = {
      status = 200,
      body = vim.fn.json_encode({ repo("awesome-nix", { "awesome-list" }), repo("dotfiles") }),
      headers = {
        link = '<https://api.github.com/users/mipmip/repos?per_page=100&page=2>; rel="next"',
      },
    },
    ["GET https://api.github.com/users/mipmip/repos?per_page=100&page=2"] = {
      status = 200,
      body = vim.fn.json_encode({
        repo("awesome-vim", { "awesome-list" }),
        repo("secret", { "private" }, { archived = true }),
      }),
      headers = {},
    },
  }, function()
    local out = discovery.discover_rule(
      gh_provider,
      { provider = "gh", owner = "mipmip", topics = { "awesome-list" } }
    )
    local ids = {}
    for _, e in ipairs(out) do
      table.insert(ids, e.repo)
    end
    table.sort(ids)
    MiniTest.expect.equality(ids, { "gh:mipmip/awesome-nix", "gh:mipmip/awesome-vim" })
  end)
end

T["github: org endpoint and name_glob"] = function()
  with_canned({
    ["GET https://api.github.com/users/TechNative-B-V"] = {
      status = 200,
      body = vim.fn.json_encode({ type = "Organization" }),
      headers = {},
    },
    ["GET https://api.github.com/orgs/TechNative-B-V/repos?per_page=100&page=1"] = {
      status = 200,
      body = vim.fn.json_encode({
        repo("awesome-foo"),
        repo("bar"),
        repo("my-fork", {}, { fork = true }),
      }),
      headers = {},
    },
  }, function()
    local out = discovery.discover_rule(
      gh_provider,
      { provider = "gh", owner = "TechNative-B-V", name_glob = "awesome-*" }
    )
    MiniTest.expect.equality(#out, 1)
    MiniTest.expect.equality(out[1].repo, "gh:TechNative-B-V/awesome-foo")
  end)
end

T["forgejo: paginated listing with X-Total-Count"] = function()
  local page1, page2 = {}, {}
  for i = 1, 50 do
    table.insert(page1, repo("r" .. i, i == 1 and { "awesome-list" } or {}))
  end
  for i = 1, 3 do
    table.insert(page2, repo("x" .. i))
  end
  with_canned({
    ["GET https://codeberg.org/api/v1/users/mipmip/repos?limit=50&page=1"] = {
      status = 200,
      body = vim.fn.json_encode(page1),
      headers = { ["x-total-count"] = "53" },
    },
    ["GET https://codeberg.org/api/v1/users/mipmip/repos?limit=50&page=2"] = {
      status = 200,
      body = vim.fn.json_encode(page2),
      headers = { ["x-total-count"] = "53" },
    },
  }, function()
    local out = discovery.discover_rule(
      cb_provider,
      { provider = "cb", owner = "mipmip", topics = { "awesome-list" } }
    )
    MiniTest.expect.equality(#out, 1)
    MiniTest.expect.equality(out[1].repo, "cb:mipmip/r1")
  end)
end

T["gitlab: X-Next-Page pagination"] = function()
  with_canned({
    ["GET https://gitlab.com/api/v4/users/mipmip/projects?per_page=100&page=1"] = {
      status = 200,
      body = vim.fn.json_encode({
        { path = "awesome-gl", topics = { "awesome-list" } },
        { path = "other" },
      }),
      headers = { ["x-next-page"] = "2" },
    },
    ["GET https://gitlab.com/api/v4/users/mipmip/projects?per_page=100&page=2"] = {
      status = 200,
      body = vim.fn.json_encode({ { path = "awesome-gl-2", topics = { "awesome-list" } } }),
      headers = {},
    },
  }, function()
    local out = discovery.discover_rule(
      gl_provider,
      { provider = "gl", owner = "mipmip", topics = { "awesome-list" } }
    )
    MiniTest.expect.equality(#out, 2)
    MiniTest.expect.equality(out[1].repo, "gl:mipmip/awesome-gl")
    MiniTest.expect.equality(out[2].repo, "gl:mipmip/awesome-gl-2")
  end)
end

T["discover: one failing rule keeps the other results"] = function()
  local hip_cfg = { providers = { gh_provider, cb_provider } }
  with_canned({
    ["GET https://api.github.com/users/mipmip"] = {
      status = 200,
      body = vim.fn.json_encode({ type = "User" }),
      headers = {},
    },
    ["GET https://api.github.com/users/mipmip/repos?per_page=100&page=1"] = {
      status = 200,
      body = vim.fn.json_encode({ repo("awesome-nix", { "awesome-list" }) }),
      headers = {},
    },
  }, function()
    local rules = {
      { provider = "gh", owner = "mipmip", topics = { "awesome-list" } },
      { provider = "cb", owner = "mipmip", topics = { "awesome-list" } },
    }
    local result = discovery.discover(rules, hip_cfg)
    MiniTest.expect.equality(#result.lists, 1)
    MiniTest.expect.equality(result.lists[1].repo, "gh:mipmip/awesome-nix")
    MiniTest.expect.equality(#result.errors, 1)
  end)
end

return T
