local config = require("awesome.core.config")

local T = MiniTest.new_set()

local function expect_match(s, pat)
  MiniTest.expect.equality(s:match(pat) ~= nil, true)
end

T["defaults"] = function()
  local c = config.setup({})
  MiniTest.expect.equality(c.registry, "gh:mipmip/awesome-registry")
  MiniTest.expect.equality(c.panel.side, "left")
  MiniTest.expect.equality(c.panel.width, 40)
  MiniTest.expect.equality(c.refresh_interval_seconds, 86400)
  MiniTest.expect.equality(c.auto_clone, true)
end

T["deep merge keeps sibling defaults"] = function()
  local c = config.setup({ panel = { width = 50 } })
  MiniTest.expect.equality(c.panel.width, 50)
  MiniTest.expect.equality(c.panel.side, "left")
end

T["valid options accepted"] = function()
  local c = config.setup({
    registry = "cb:someone/awesome-thing",
    refresh_interval = "30m",
    max_jobs = 8,
    auto_clone = false,
    clone_url_template = "file:///fx/{owner}/{repo}.git",
    link_check = { timeout = 5, concurrency = 2 },
    lint = { disable = { "alphabetical" } },
  })
  MiniTest.expect.equality(c.registry, "cb:someone/awesome-thing")
  MiniTest.expect.equality(c.refresh_interval_seconds, 1800)
  MiniTest.expect.equality(c.max_jobs, 8)
  MiniTest.expect.equality(c.auto_clone, false)
  MiniTest.expect.equality(c.link_check.timeout, 5)
  MiniTest.expect.equality(c.link_check.concurrency, 2)
  MiniTest.expect.equality(c.lint.disable, { "alphabetical" })
end

T["unknown key names the key"] = function()
  local ok, err = pcall(config.setup, { registri = "gh:a/b" })
  MiniTest.expect.equality(ok, false)
  expect_match(err, "registri")
end

T["unknown nested key names the dotted key"] = function()
  local ok, err = pcall(config.setup, { panel = { widht = 50 } })
  MiniTest.expect.equality(ok, false)
  expect_match(err, "panel%.widht")
end

T["wrong type names the key"] = function()
  local ok, err = pcall(config.setup, { max_jobs = "four" })
  MiniTest.expect.equality(ok, false)
  expect_match(err, "max_jobs")
end

T["invalid enum names the key"] = function()
  local ok, err = pcall(config.setup, { panel = { side = "up" } })
  MiniTest.expect.equality(ok, false)
  expect_match(err, "panel%.side")
end

T["bad registry format names the key"] = function()
  local ok, err = pcall(config.setup, { registry = "not a ref" })
  MiniTest.expect.equality(ok, false)
  expect_match(err, "registry")
end

T["bad duration names the key"] = function()
  local ok, err = pcall(config.setup, { refresh_interval = "whenever" })
  MiniTest.expect.equality(ok, false)
  expect_match(err, "refresh_interval")
end

T["parse_duration"] = function()
  MiniTest.expect.equality(config.parse_duration("30m"), 1800)
  MiniTest.expect.equality(config.parse_duration("6h"), 21600)
  MiniTest.expect.equality(config.parse_duration("1d"), 86400)
  MiniTest.expect.equality(config.parse_duration("45s"), 45)
  MiniTest.expect.equality(config.parse_duration("10w"), nil)
  MiniTest.expect.equality(config.parse_duration(5), nil)
end

T["non-table opts rejected"] = function()
  local ok, err = pcall(config.setup, "nope")
  MiniTest.expect.equality(ok, false)
  expect_match(err, "table")
end

return T
