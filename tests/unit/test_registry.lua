local registry = require("awesome.core.registry")
local yaml = require("awesome.core.yaml")

local T = MiniTest.new_set()

local known = { gh = true, cb = true, gl = true }

local function expect_match(s, pat)
  MiniTest.expect.equality(tostring(s):match(pat) ~= nil, true)
end

local function parse(s)
  return registry.validate(yaml.parse(s), known)
end

T["valid fixture registry"] = function()
  local t = parse(require("helpers.fixtures").default_registry_yaml)
  MiniTest.expect.equality(t.version, 1)
  MiniTest.expect.equality(#t.lists, 1)
  MiniTest.expect.equality(t.lists[1].repo, "gh:mipmip/awesome-nix")
  MiniTest.expect.equality(t.discovery, {})
  MiniTest.expect.equality(t.exclude, {})
end

T["full valid registry with discovery"] = function()
  local t = parse(table.concat({
    "version: 1",
    'refresh_interval: "6h"',
    "lists:",
    "  - repo: gh:mipmip/awesome-nix",
    "    name: Awesome Nix",
    "    readme: README.md",
    "discovery:",
    "  - provider: gh",
    "    owner: mipmip",
    "    topics: [awesome-list]",
    '    name_glob: "awesome-*"',
    "exclude:",
    "  - gh:mipmip/awesome-old",
  }, "\n"))
  MiniTest.expect.equality(t.lists[1].name, "Awesome Nix")
  MiniTest.expect.equality(t.discovery[1].topics, { "awesome-list" })
  MiniTest.expect.equality(t.discovery[1].name_glob, "awesome-*")
  MiniTest.expect.equality(t.exclude, { "gh:mipmip/awesome-old" })
end

T["unknown key errors with dotted path"] = function()
  local ok, err = pcall(parse, "version: 1\nlizts: []")
  MiniTest.expect.equality(ok, false)
  expect_match(err, "lizts")
  local ok2, err2 = pcall(parse, "version: 1\nlists:\n  - repo: gh:a/b\n    naem: x")
  MiniTest.expect.equality(ok2, false)
  expect_match(err2, "lists%[1%]%.naem")
end

T["bad version"] = function()
  local ok, err = pcall(parse, "version: 2")
  MiniTest.expect.equality(ok, false)
  expect_match(err, "version")
end

T["bad list entry"] = function()
  local ok, err = pcall(parse, "version: 1\nlists:\n  - repo: nope")
  MiniTest.expect.equality(ok, false)
  expect_match(err, "lists")
end

T["unknown provider short in discovery"] = function()
  local ok, err = pcall(parse, "version: 1\ndiscovery:\n  - provider: zz\n    owner: mipmip")
  MiniTest.expect.equality(ok, false)
  expect_match(err, "provider")
end

T["merge: explicit wins, exclude removes, sorted"] = function()
  local out = registry.merge(
    { { repo = "gh:a/one", name = "X" } },
    { { repo = "gh:a/one", name = "Y" }, { repo = "gh:b/two" } },
    { "gh:b/two" }
  )
  MiniTest.expect.equality(#out, 1)
  MiniTest.expect.equality(out[1].repo, "gh:a/one")
  MiniTest.expect.equality(out[1].name, "X")
  local sorted = registry.merge({}, { { repo = "gh:b/b" }, { repo = "gh:a/a" } }, {})
  MiniTest.expect.equality(sorted[1].repo, "gh:a/a")
  MiniTest.expect.equality(sorted[2].repo, "gh:b/b")
end

T["example registry validates"] = function()
  local t = registry.validate(yaml.parse_file("examples/awesome-registry/registry.yaml"), known)
  MiniTest.expect.equality(t.version, 1)
end

T["README cannot leave the clone"] = function()
  local ok = pcall(
    require("awesome.core.registry").validate,
    { version = 1, lists = { { repo = "gh:a/b", readme = "../outside.md" } } },
    { gh = true }
  )
  MiniTest.expect.equality(ok, false)
end
return T
