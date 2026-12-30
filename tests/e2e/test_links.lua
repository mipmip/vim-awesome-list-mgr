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

T["K reports 404 and timeout, retries 405"] = function()
  local server = fixtures.start_http_server()
  local env = make_env()
  local child, saved = start_indexed_child(env, { link_check = { timeout = 1, concurrency = 2 } })
  child.cmd("Awesome switch gh:mipmip/awesome-nix")
  local lines = { "# Test", "## Links" }
  for _, path in ipairs({ "ok", "missing", "get-only", "slow" }) do
    table.insert(lines, "- [test](" .. server.url .. "/" .. path .. ")")
  end
  child.api.nvim_buf_set_lines(0, 0, -1, false, lines)
  child.cmd("write")
  child.cmd("tabprevious")
  child.cmd("Awesome")
  child.type_keys("K")
  MiniTest.expect.equality(
    child.lua_get([[vim.wait(5000,function() return #vim.fn.getqflist()==2 end)]]),
    true
  )
  local q = child.fn.getqflist()
  MiniTest.expect.equality({ q[1].lnum, q[2].lnum }, { 4, 6 })
  fixtures.stop_child(child, saved)
  env.cleanup()
  server.stop()
end
return T
