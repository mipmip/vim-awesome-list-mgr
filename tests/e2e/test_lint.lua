local fixtures = require("helpers.fixtures")

local T = MiniTest.new_set()

local function make_env()
  local env = fixtures.make_env()
  fixtures.make_registry(
    env,
    table.concat({
      "version: 1",
      "refresh_interval: 24h",
      "lists:",
      "  - repo: gh:mipmip/awesome-nix",
      "discovery: []",
      "exclude: []",
      "",
    }, "\n")
  )
  fixtures.make_list_remote(env, "awesome-nix")
  return env
end

local function start_indexed_child(env, opts)
  local child = MiniTest.new_child_neovim()
  local saved = fixtures.start_child(child, env, opts or {})
  child.lua([[require("awesome").refresh()]])
  MiniTest.expect.equality(child.lua_get([[require("awesome.core.jobs").wait_all(30000)]]), true)
  return child, saved
end

T["L identifies unsorted entries by file and line"] = function()
  local env = make_env()
  local child, saved = start_indexed_child(env)
  child.cmd("Awesome")
  child.type_keys("L")
  local q = child.fn.getqflist()
  MiniTest.expect.equality(#q, 1)
  MiniTest.expect.equality(q[1].lnum, 14)
  MiniTest.expect.equality(q[1].text:find("order") ~= nil, true)
  MiniTest.expect.equality(
    child.api.nvim_buf_get_name(q[1].bufnr),
    env.home .. "/gh.mipmip/awesome-nix/README.md"
  )
  fixtures.stop_child(child, saved)
  env.cleanup()
end
return T
