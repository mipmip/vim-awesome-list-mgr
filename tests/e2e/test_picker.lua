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

local function start_indexed_child(env)
  local child = MiniTest.new_child_neovim()
  local saved = fixtures.start_child(child, env, {})
  child.lua([[require("awesome").refresh()]])
  MiniTest.expect.equality(child.lua_get([[require("awesome.core.jobs").wait_all(30000)]]), true)
  return child, saved
end

local function picker_text(child)
  local buf = child.lua_get([[require("awesome.picker")._buf]])
  return table.concat(child.api.nvim_buf_get_lines(buf, 0, -1, false), "\n")
end

T["open with initial query filters results"] = function()
  local env = make_env()
  local child, saved = start_indexed_child(env)
  child.cmd("Awesome search nixfmt")
  MiniTest.expect.equality(child.lua_get([[require("awesome.picker").is_open()]]), true)
  local text = picker_text(child)
  MiniTest.expect.equality(text:match("^> nixfmt") ~= nil, true)
  MiniTest.expect.equality(text:match("nixfmt") ~= nil, true)
  MiniTest.expect.equality(text:match("alejandra") == nil, true)
  child.type_keys("<Esc>")
  MiniTest.expect.equality(child.lua_get([[require("awesome.picker").is_open()]]), false)
  fixtures.stop_child(child, saved)
  env.cleanup()
end

T["typing a query updates results and moves selection"] = function()
  local env = make_env()
  local child, saved = start_indexed_child(env)
  child.cmd("Awesome search")
  child.type_keys("statix")
  local text = picker_text(child)
  MiniTest.expect.equality(text:match("statix") ~= nil, true)
  MiniTest.expect.equality(child.lua_get([[require("awesome.picker")._sel]]), 1)
  child.type_keys("<C-n>")
  MiniTest.expect.equality(child.lua_get([[require("awesome.picker")._sel]]), 2)
  child.type_keys("<C-p>")
  MiniTest.expect.equality(child.lua_get([[require("awesome.picker")._sel]]), 1)
  fixtures.stop_child(child, saved)
  env.cleanup()
end

T["enter selects the highlighted result"] = function()
  local env = make_env()
  local child, saved = start_indexed_child(env)
  child.lua([[_G.switched = nil]])
  child.cmd("Awesome search nixfmt")
  child.type_keys("<CR>")
  MiniTest.expect.equality(child.lua_get([[require("awesome.picker").is_open()]]), false)
  fixtures.stop_child(child, saved)
  env.cleanup()
end

T["empty index shows hint and does not error"] = function()
  local env = fixtures.make_env()
  local child = MiniTest.new_child_neovim()
  local saved = fixtures.start_child(child, env, { auto_clone = false })
  child.cmd("Awesome search")
  MiniTest.expect.equality(picker_text(child):match("no lists indexed yet") ~= nil, true)
  child.type_keys("<Esc>")
  fixtures.stop_child(child, saved)
  env.cleanup()
end

T["screenshot shows prompt and results"] = function()
  local env = make_env()
  local child, saved = start_indexed_child(env)
  child.cmd("Awesome search nix")
  local shot = child.get_screenshot()
  local rows = {}
  for _, row in ipairs(shot.text) do
    table.insert(rows, table.concat(row))
  end
  MiniTest.expect.equality(table.concat(rows, "\n"):match("nixfmt") ~= nil, true)
  child.type_keys("<Esc>")
  fixtures.stop_child(child, saved)
  env.cleanup()
end

T["slash in the panel opens the picker"] = function()
  local env = make_env()
  local child, saved = start_indexed_child(env)
  child.cmd("Awesome")
  child.type_keys("/")
  MiniTest.expect.equality(child.lua_get([[require("awesome.picker").is_open()]]), true)
  child.type_keys("<Esc>")
  fixtures.stop_child(child, saved)
  env.cleanup()
end

return T
