local command = require("awesome.command")

local T = MiniTest.new_set()

local function expect_match(s, pat)
  MiniTest.expect.equality(s:match(pat) ~= nil, true)
end

local function with_stub(fn)
  return function()
    command.subcommands = {}
    command.register("panel", { run = function() end })
    command.register("search", { run = function() end })
    fn()
    command.subcommands = {}
  end
end

T["dispatch calls the subcommand"] = with_stub(function()
  local called = nil
  command.subcommands.panel = {
    run = function(args)
      called = args
    end,
  }
  command.run("panel extra args")
  MiniTest.expect.equality(called, "extra args")
end)

T["unknown subcommand error lists valid ones"] = with_stub(function()
  local ok, err = pcall(command.run, "frobnicate")
  MiniTest.expect.equality(ok, false)
  expect_match(err, "frobnicate")
  expect_match(err, "panel")
  expect_match(err, "search")
end)

T["completion filters by prefix"] = with_stub(function()
  MiniTest.expect.equality(command.complete("p"), { "panel" })
  MiniTest.expect.equality(command.complete(""), { "panel", "search" })
  MiniTest.expect.equality(command.complete("zzz"), {})
end)

T["user command registered and runs"] = function()
  command.subcommands = {}
  local ran = false
  command.register("panel", {
    run = function()
      ran = true
    end,
  })
  command.setup_user_command()
  vim.cmd("Awesome panel")
  MiniTest.expect.equality(ran, true)
  local ok, err = pcall(vim.cmd, "Awesome bogus")
  MiniTest.expect.equality(ok, false)
  expect_match(err, "bogus")
  command.subcommands = {}
end

return T
