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
      "  - repo: gh:mipmip/awesome-vim",
      "discovery: []",
      "exclude: []",
      "",
    }, "\n")
  )
  fixtures.make_list_remote(env, "awesome-nix")
  fixtures.make_list_remote(env, "awesome-vim")
  return env
end

local function start_indexed_child(env)
  local child = MiniTest.new_child_neovim()
  local saved = fixtures.start_child(child, env, {})
  child.lua([[require("awesome").refresh()]])
  MiniTest.expect.equality(child.lua_get([[require("awesome.core.jobs").wait_all(30000)]]), true)
  return child, saved
end

local function panel_lines(child)
  local buf = child.lua_get([[require("awesome.panel")._buf]])
  return child.api.nvim_buf_get_lines(buf, 0, -1, false)
end

local function panel_text(child)
  return table.concat(panel_lines(child), "\n")
end

T["toggle opens and closes the panel"] = function()
  local env = make_env()
  local child, saved = start_indexed_child(env)
  child.cmd("Awesome")
  MiniTest.expect.equality(child.lua_get([[require("awesome.panel").is_open()]]), true)
  child.cmd("Awesome panel")
  MiniTest.expect.equality(child.lua_get([[require("awesome.panel").is_open()]]), false)
  child.cmd("Awesome panel")
  MiniTest.expect.equality(child.lua_get([[require("awesome.panel").is_open()]]), true)
  child.type_keys("q")
  MiniTest.expect.equality(child.lua_get([[require("awesome.panel").is_open()]]), false)
  fixtures.stop_child(child, saved)
  env.cleanup()
end

T["renders lists with markers and expands sections"] = function()
  local env = make_env()
  local child, saved = start_indexed_child(env)
  child.cmd("Awesome")
  local text = panel_text(child)
  MiniTest.expect.equality(text:match("Awesome Fixture") ~= nil, true)
  MiniTest.expect.equality(text:match("awesome%-nix") == nil, true)
  local count = select("2", text:gsub("Awesome Fixture", ""))
  MiniTest.expect.equality(count, 2)
  local sections = select("2", text:gsub("Tools  %(3%)", ""))
  MiniTest.expect.equality(sections, 2)
  child.type_keys("o")
  MiniTest.expect.equality(select("2", panel_text(child):gsub("Tools  %(3%)", "")), 1)
  child.type_keys("o")
  MiniTest.expect.equality(select("2", panel_text(child):gsub("Tools  %(3%)", "")), 2)
  fixtures.stop_child(child, saved)
  env.cleanup()
end

T["screenshot shows the panel"] = function()
  local env = make_env()
  local child, saved = start_indexed_child(env)
  child.cmd("Awesome")
  local shot = child.get_screenshot()
  local rows = {}
  for _, row in ipairs(shot.text) do
    table.insert(rows, table.concat(row))
  end
  MiniTest.expect.equality(table.concat(rows, "\n"):match("Awesome Fixture") ~= nil, true)
  fixtures.stop_child(child, saved)
  env.cleanup()
end

T["re-render on AwesomeIndexUpdated keeps expansion and cursor"] = function()
  local env = make_env()
  local child, saved = start_indexed_child(env)
  child.cmd("Awesome")
  child.lua([[vim.api.nvim_win_set_cursor(require("awesome.panel")._win, { 2, 0 })]])
  child.type_keys("o")
  MiniTest.expect.equality(panel_text(child):match("nixfmt") ~= nil, true)
  child.lua([[vim.api.nvim_win_set_cursor(require("awesome.panel")._win, { 3, 0 })]])
  child.lua([[vim.api.nvim_exec_autocmds("User", { pattern = "AwesomeIndexUpdated" })]])
  child.lua([[vim.wait(200, function() return false end)]])
  local cursor_id = child.lua_get([[require("awesome.panel")._cursor_id]])
  MiniTest.expect.equality(cursor_id:match("^E:") ~= nil, true)
  MiniTest.expect.equality(panel_text(child):match("nixfmt") ~= nil, true)
  fixtures.stop_child(child, saved)
  env.cleanup()
end

T["follows the active list on TabEnter"] = function()
  local env = make_env()
  local child, saved = start_indexed_child(env)
  child.cmd("Awesome")
  local path = env.home .. "/gh.mipmip/awesome-nix"
  child.cmd("tabnew")
  child.lua("vim.cmd('tcd " .. path .. "')")
  child.cmd("tabprevious")
  child.cmd("tabnext")
  child.lua([[vim.wait(200, function() return false end)]])
  MiniTest.expect.equality(
    child.lua_get([[require("awesome.panel")._cursor_id]]),
    "L:gh:mipmip/awesome-nix"
  )
  child.cmd("tabclose")
  fixtures.stop_child(child, saved)
  env.cleanup()
end

T["empty index shows a hint"] = function()
  local env = fixtures.make_env()
  local child = MiniTest.new_child_neovim()
  local saved = fixtures.start_child(child, env, { auto_clone = false })
  child.cmd("Awesome")
  MiniTest.expect.equality(panel_text(child):match("no lists indexed yet") ~= nil, true)
  fixtures.stop_child(child, saved)
  env.cleanup()
end

T["unbuilt action notifies not available yet"] = function()
  local env = make_env()
  local child, saved = start_indexed_child(env)
  child.lua([[
    _G.n = {}
    vim.notify = function(m, _l)
      table.insert(_G.n, tostring(m))
    end
  ]])
  child.cmd("Awesome")
  child.type_keys("a")
  local joined = table.concat(child.lua_get([[_G.n]]), "\n")
  MiniTest.expect.equality(joined:match("not available yet") ~= nil, true)
  MiniTest.expect.equality(child.lua_get([[require("awesome.panel").is_open()]]), true)
  fixtures.stop_child(child, saved)
  env.cleanup()
end

T["help popup lists the keys"] = function()
  local env = make_env()
  local child, saved = start_indexed_child(env)
  child.cmd("Awesome")
  child.type_keys("?")
  local buf = child.api.nvim_get_current_buf()
  local text = table.concat(child.api.nvim_buf_get_lines(buf, 0, -1, false), "\n")
  MiniTest.expect.equality(text:match("expand/collapse") ~= nil, true)
  child.type_keys("q")
  MiniTest.expect.equality(child.lua_get([[require("awesome.panel").is_open()]]), true)
  fixtures.stop_child(child, saved)
  env.cleanup()
end

return T
