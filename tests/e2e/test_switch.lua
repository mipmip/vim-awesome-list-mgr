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

T["switch opens a new tab with tcd and README"] = function()
  local env = make_env()
  local child, saved = start_indexed_child(env)
  child.cmd("Awesome switch gh:mipmip/awesome-nix")
  MiniTest.expect.equality(child.lua_get([[#vim.api.nvim_list_tabpages()]]), 2)
  MiniTest.expect.equality(
    child.lua_get([[vim.fn.getcwd(-1, 0)]]),
    env.home .. "/gh.mipmip/awesome-nix"
  )
  local buf = child.api.nvim_get_current_buf()
  local name = child.api.nvim_buf_get_name(buf)
  MiniTest.expect.equality(name:match("awesome%-nix/README%.md$") ~= nil, true)
  fixtures.stop_child(child, saved)
  env.cleanup()
end

T["switch reuses an open tab and jumps to the line"] = function()
  local env = make_env()
  local child, saved = start_indexed_child(env)
  child.cmd("Awesome switch gh:mipmip/awesome-nix")
  child.cmd("tabprevious")
  child.lua([[require("awesome").switch("gh:mipmip/awesome-nix", 13)]])
  MiniTest.expect.equality(child.lua_get([[#vim.api.nvim_list_tabpages()]]), 2)
  MiniTest.expect.equality(
    child.lua_get([[vim.fn.getcwd(-1, 0)]]),
    env.home .. "/gh.mipmip/awesome-nix"
  )
  MiniTest.expect.equality(child.lua_get([==[vim.api.nvim_win_get_cursor(0)[1]]==]), 13)
  fixtures.stop_child(child, saved)
  env.cleanup()
end

T["switch clones on demand when not cloned"] = function()
  local env = make_env()
  local child, saved = start_indexed_child(env, { auto_clone = false })
  MiniTest.expect.equality(
    child.lua_get([[vim.fn.isdirectory(']] .. env.home .. [[/gh.mipmip/awesome-nix')]]),
    0
  )
  child.lua([[require("awesome").switch("gh:mipmip/awesome-nix")]])
  MiniTest.expect.equality(
    child.lua_get([[vim.fn.isdirectory(']] .. env.home .. [[/gh.mipmip/awesome-nix')]]),
    1
  )
  MiniTest.expect.equality(
    child.lua_get([[vim.fn.getcwd(-1, 0)]]),
    env.home .. "/gh.mipmip/awesome-nix"
  )
  fixtures.stop_child(child, saved)
  env.cleanup()
end

T["panel enter switches to the node"] = function()
  local env = make_env()
  local child, saved = start_indexed_child(env)
  child.cmd("Awesome")
  child.lua([[vim.api.nvim_win_set_cursor(require("awesome.panel")._win, { 2, 0 })]])
  child.type_keys("<CR>")
  MiniTest.expect.equality(
    child.lua_get([[vim.fn.getcwd(-1, 0)]]),
    env.home .. "/gh.mipmip/awesome-nix"
  )
  MiniTest.expect.equality(child.lua_get([==[vim.api.nvim_win_get_cursor(0)[1]]==]), 11)
  fixtures.stop_child(child, saved)
  env.cleanup()
end

T["picker select switches and jumps"] = function()
  local env = make_env()
  local child, saved = start_indexed_child(env)
  child.cmd("Awesome search nixfmt")
  child.type_keys("<CR>")
  MiniTest.expect.equality(child.lua_get([[require("awesome.picker").is_open()]]), false)
  MiniTest.expect.equality(
    child.lua_get([[vim.fn.getcwd(-1, 0)]]),
    env.home .. "/gh.mipmip/awesome-nix"
  )
  MiniTest.expect.equality(child.lua_get([==[vim.api.nvim_win_get_cursor(0)[1]]==]), 13)
  fixtures.stop_child(child, saved)
  env.cleanup()
end

T["switch command completes list ids"] = function()
  local env = make_env()
  local child, saved = start_indexed_child(env)
  local out =
    child.lua_get([[require("awesome.command").subcommands.switch.complete("gh:mipmip/awesome")]])
  MiniTest.expect.equality(out, { "gh:mipmip/awesome-nix" })
  fixtures.stop_child(child, saved)
  env.cleanup()
end

return T
