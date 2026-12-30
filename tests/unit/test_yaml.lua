local yaml = require("awesome.core.yaml")

local T = MiniTest.new_set()

local function expect_match(s, pat)
  MiniTest.expect.equality(s:match(pat) ~= nil, true)
end

T["parses hip's example config"] = function()
  local cfg = yaml.parse_file("tests/fixtures/hip-config.example.yaml")
  MiniTest.expect.equality(cfg.base_dir, "~")
  expect_match(cfg.clone_pattern_tpl, "{{%.Short}}")
  local gh
  for _, p in ipairs(cfg.providers) do
    if p.short == "gh" then
      gh = p
    end
  end
  MiniTest.expect.equality(gh ~= nil, true)
  MiniTest.expect.equality(gh.type, "github")
  MiniTest.expect.equality(gh.username, "mipmip")
  MiniTest.expect.equality(gh.web_url, "https://github.com")
  MiniTest.expect.equality(gh.clone_protocol, "ssh")
  MiniTest.expect.equality(gh.include_archived, false)
  MiniTest.expect.equality(gh.include_forks, true)
  MiniTest.expect.equality(gh.auth.cli, "gh")
  MiniTest.expect.equality(gh.auth.env, "HIP_GITHUB_TOKEN")
end

T["scalars"] = function()
  local y = yaml.parse(
    "a: 1\nb: 1.5\nc: true\nd: false\ne: null\nf: ~\ng: hello world\nh: 'single'\ni: \"double\"\n"
  )
  MiniTest.expect.equality(y.a, 1)
  MiniTest.expect.equality(y.b, 1.5)
  MiniTest.expect.equality(y.c, true)
  MiniTest.expect.equality(y.d, false)
  MiniTest.expect.equality(y.e, nil)
  MiniTest.expect.equality(y.f, "~")
  MiniTest.expect.equality(y.g, "hello world")
  MiniTest.expect.equality(y.h, "single")
  MiniTest.expect.equality(y.i, "double")
end

T["nested maps and sequences"] = function()
  local y = yaml.parse(table.concat({
    "version: 1",
    "lists:",
    "  - repo: gh:a/b",
    "    name: A",
    "  - repo: gh:c/d",
    "discovery:",
    "  - provider: gh",
    "    topics: [awesome-list, nix]",
    '    name_glob: "awesome-*"',
    "exclude: []",
  }, "\n"))
  MiniTest.expect.equality(y.version, 1)
  MiniTest.expect.equality(#y.lists, 2)
  MiniTest.expect.equality(y.lists[1].repo, "gh:a/b")
  MiniTest.expect.equality(y.lists[1].name, "A")
  MiniTest.expect.equality(y.discovery[1].provider, "gh")
  MiniTest.expect.equality(y.discovery[1].topics, { "awesome-list", "nix" })
  MiniTest.expect.equality(y.discovery[1].name_glob, "awesome-*")
  MiniTest.expect.equality(y.exclude, {})
end

T["comments and blank lines"] = function()
  local y = yaml.parse("# top\na: 1 # trailing\n\n# mid\nb: 2\n")
  MiniTest.expect.equality(y.a, 1)
  MiniTest.expect.equality(y.b, 2)
end

T["hash inside quoted string is kept"] = function()
  local y = yaml.parse("a: \"x # y\"\nb: 'z # w'\n")
  MiniTest.expect.equality(y.a, "x # y")
  MiniTest.expect.equality(y.b, "z # w")
end

T["malformed input errors"] = function()
  local ok, err = pcall(yaml.parse, "a: [1, 2\nb: 2")
  MiniTest.expect.equality(ok, false)
  local ok2, err2 = pcall(yaml.parse, "a: 1\na: 2")
  MiniTest.expect.equality(ok2, false)
  expect_match(err2, "duplicate")
end

T["empty input"] = function()
  MiniTest.expect.equality(yaml.parse(""), {})
  MiniTest.expect.equality(yaml.parse("# only comment\n"), {})
end

return T
