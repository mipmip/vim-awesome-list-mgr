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

local eq = MiniTest.expect.equality
T["add edit delete via panel and undo"] = function()
  local env = make_env()
  local child, saved = start_indexed_child(env)
  child.lua([[
 vim.ui.input=function(opts,cb) cb(table.remove(_G.answers,1)) end
 vim.ui.select=function(items,opts,cb) cb("Yes") end
 _G.answers={"AAA","https://a","Added.","BBB","https://b","Edited."}
 ]])
  child.cmd("Awesome")
  child.type_keys("j", "a")
  eq(child.api.nvim_get_current_line(), "- [AAA](https://a) - Added.")
  child.cmd("write")
  child.cmd("tabprevious")
  child.type_keys("2G", "o", "3G", "e")
  eq(child.api.nvim_get_current_line(), "- [BBB](https://b) - Edited.")
  child.cmd("write")
  child.cmd("tabprevious")
  child.type_keys("3G", "d")
  eq(child.api.nvim_get_current_line():match("nixfmt") ~= nil, true)
  child.cmd("undo")
  eq(child.api.nvim_buf_get_lines(0, 12, 13, false)[1], "- [BBB](https://b) - Edited.")
  fixtures.stop_child(child, saved)
  env.cleanup()
end
T["sort and move via panel are undoable"] = function()
  local env = make_env()
  local child, saved = start_indexed_child(env)
  child.lua([[vim.ui.select=function(items,opts,cb) cb(items[1]) end]])
  child.cmd("Awesome")
  child.type_keys("j", "s")
  local function lines()
    return child.api.nvim_buf_get_lines(0, 0, -1, false)
  end
  eq(lines()[13]:match("alejandra") ~= nil, true)
  child.cmd("undo")
  eq(lines()[13]:match("nixfmt") ~= nil, true)
  local before = lines()
  child.cmd("tabprevious")
  child.type_keys("2G", "o", "3G", "m")
  eq(lines()[21]:match("nixfmt") ~= nil, true)
  child.cmd("undo")
  eq(lines(), before)
  fixtures.stop_child(child, saved)
  env.cleanup()
end
return T
