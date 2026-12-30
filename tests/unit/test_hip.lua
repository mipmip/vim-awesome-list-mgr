local hip = require("awesome.core.hip")
local yaml = require("awesome.core.yaml")

local T = MiniTest.new_set()

local function expect_match(s, pat)
  MiniTest.expect.equality(tostring(s):match(pat) ~= nil, true)
end

local function make_cfg(overrides)
  local cfg = {
    base_dir = "/home/pim",
    clone_pattern_tpl = "{{.BaseDir}}/{{.Short}}.{{.OwnerLower}}/{{.Repo}}",
    providers = {
      {
        name = "github-mipmip",
        type = "github",
        short = "gh",
        web_url = "https://github.com",
        clone_protocol = "ssh",
      },
      {
        name = "codeberg",
        type = "codeberg",
        short = "cb",
        web_url = "https://codeberg.org",
        clone_protocol = "https",
      },
    },
  }
  return hip.normalize(vim.tbl_deep_extend("force", cfg, overrides or {}))
end

T["default template matches hip"] = function()
  local cfg = make_cfg()
  local r = hip.resolve(cfg, "gh:TechNative-B-V/foo")
  MiniTest.expect.equality(r.path, "/home/pim/gh.technative-b-v/foo")
end

T["per-provider template override wins"] = function()
  local cfg = make_cfg({
    providers = {
      {
        name = "github-mipmip",
        type = "github",
        short = "gh",
        web_url = "https://github.com",
        clone_pattern_tpl = "{{.BaseDir}}/custom/{{.Repo}}",
      },
    },
  })
  local r = hip.resolve(cfg, "gh:mipmip/awesome-nix")
  MiniTest.expect.equality(r.path, "/home/pim/custom/awesome-nix")
end

T["path escaping base_dir errors"] = function()
  local cfg = make_cfg({ clone_pattern_tpl = "{{.BaseDir}}/../escape" })
  local ok, err = pcall(hip.resolve, cfg, "gh:a/b")
  MiniTest.expect.equality(ok, false)
  expect_match(err, "escapes base_dir")
end

T["unknown template field errors"] = function()
  local cfg = make_cfg({ clone_pattern_tpl = "{{.Bogus}}" })
  local ok, err = pcall(hip.resolve, cfg, "gh:a/b")
  MiniTest.expect.equality(ok, false)
  expect_match(err, "Bogus")
end

T["tilde expansion in base_dir"] = function()
  local cfg = make_cfg({ base_dir = "~/ghroot" })
  local r = hip.resolve(cfg, "gh:mipmip/awesome-nix")
  MiniTest.expect.equality(r.path, os.getenv("HOME") .. "/ghroot/gh.mipmip/awesome-nix")
end

T["vcs rules: first match wins, then provider, global, git"] = function()
  local cfg = make_cfg({
    clone_vcs = "jj",
    providers = {
      {
        name = "github-mipmip",
        type = "github",
        short = "gh",
        web_url = "https://github.com",
        vcs_rules = {
          { match = "mipmip/dotfiles", vcs = "git" },
          { match = "mipmip/*", vcs = "jj" },
        },
      },
    },
  })
  MiniTest.expect.equality(hip.resolve(cfg, "gh:mipmip/dotfiles").vcs, "git")
  MiniTest.expect.equality(hip.resolve(cfg, "gh:mipmip/other").vcs, "jj")
  local cfg2 = make_cfg({
    providers = {
      {
        name = "p",
        type = "github",
        short = "gh",
        web_url = "https://github.com",
        clone_vcs = "jj",
      },
    },
  })
  MiniTest.expect.equality(hip.resolve(cfg2, "gh:a/b").vcs, "jj")
  MiniTest.expect.equality(hip.resolve(make_cfg(), "gh:a/b").vcs, "git")
end

T["clone urls"] = function()
  local cfg = make_cfg()
  MiniTest.expect.equality(
    hip.resolve(cfg, "gh:mipmip/awesome-nix").url,
    "git@github.com:mipmip/awesome-nix.git"
  )
  MiniTest.expect.equality(
    hip.resolve(cfg, "cb:mipmip/awesome-x").url,
    "https://codeberg.org/mipmip/awesome-x.git"
  )
  local with_tpl = hip.resolve(
    cfg,
    "gh:mipmip/awesome-nix",
    { clone_url_template = "file:///fx/{owner}/{repo}.git" }
  )
  MiniTest.expect.equality(with_tpl.url, "file:///fx/mipmip/awesome-nix.git")
end

T["unknown short lists known ones"] = function()
  local cfg = make_cfg()
  local ok, err = pcall(hip.resolve, cfg, "zz:a/b")
  MiniTest.expect.equality(ok, false)
  expect_match(err, "cb")
  expect_match(err, "gh")
end

T["config discovery order"] = function()
  local c = hip.config_candidates({ hip_config = "/x/y.yaml" })
  MiniTest.expect.equality(c[1], "/x/y.yaml")
  MiniTest.expect.equality(c[#c]:match("/.config/hip/config.yaml$") ~= nil, true)
end

T["load parses a real file"] = function()
  local f = vim.fn.tempname() .. ".yaml"
  vim.fn.writefile({
    "base_dir: /tmp/b",
    "providers:",
    "  - name: p",
    "    type: github",
    "    short: gh",
    "    web_url: https://github.com",
  }, f)
  local cfg = hip.load({ hip_config = f })
  MiniTest.expect.equality(cfg.base_dir, "/tmp/b")
  MiniTest.expect.equality(cfg.providers[1].host, "github.com")
  vim.fn.delete(f)
end

T["missing config errors with searched paths"] = function()
  local saved_home = vim.env.HOME
  local saved_xdg = vim.env.XDG_CONFIG_HOME
  vim.env.HOME = vim.fn.tempname()
  vim.env.XDG_CONFIG_HOME = nil
  local ok, err = pcall(hip.load, { hip_config = "/nonexistent/hip.yaml" })
  vim.env.HOME = saved_home
  vim.env.XDG_CONFIG_HOME = saved_xdg
  MiniTest.expect.equality(ok, false)
  expect_match(err, "no hip config")
  expect_match(err, "/nonexistent/hip%.yaml")
end

T["glob match follows path.Match semantics"] = function()
  MiniTest.expect.equality(hip.glob_match("mipmip/*", "mipmip/dotfiles"), true)
  MiniTest.expect.equality(hip.glob_match("mipmip/*", "other/dotfiles"), false)
  MiniTest.expect.equality(hip.glob_match("*/dot?iles", "mipmip/dotfiles"), true)
  MiniTest.expect.equality(hip.glob_match("a.b", "axb"), false)
end

T["parses hip's example config end to end"] = function()
  local cfg = hip.normalize(yaml.parse_file("tests/fixtures/hip-config.example.yaml"))
  local r = hip.resolve(cfg, "gh:mipmip/awesome-nix")
  MiniTest.expect.equality(r.vcs, "git")
  MiniTest.expect.equality(r.url, "git@github.com:mipmip/awesome-nix.git")
  MiniTest.expect.equality(r.path, os.getenv("HOME") .. "/gh.mipmip/awesome-nix")
end

T["hip YAML directive, indentless lists and unrelated providers preserve SSH"] = function()
  local cfg = hip.normalize(yaml.parse([[
%YAML 1.1
---
base_dir: /demo
providers:
- short: gh
  type: github
  web_url: https://github.com
  clone_protocol: ssh
- short: tg
  type: tangled
]]))
  MiniTest.expect.equality(hip.resolve(cfg, "gh:owner/x").url, "git@github.com:owner/x.git")
end
return T
