local fixtures = require("helpers.fixtures")

local T = MiniTest.new_set()

local function make_fixture_env(registry_yaml)
  local env = fixtures.make_env()
  fixtures.make_registry(env, registry_yaml or table.concat({
    "version: 1",
    "refresh_interval: 24h",
    "lists:",
    "  - repo: gh:mipmip/awesome-nix",
    "  - repo: gh:mipmip/awesome-vim",
    "discovery: []",
    "exclude: []",
    "",
  }, "\n"))
  fixtures.make_list_remote(env, "awesome-nix")
  fixtures.make_list_remote(env, "awesome-vim")
  return env
end

local function wait(child)
  return child.lua_get([[require("awesome.core.jobs").wait_all(30000)]])
end

T["fresh refresh clones and indexes all lists"] = function()
  local env = make_fixture_env(nil)
  local child = MiniTest.new_child_neovim()
  local saved = fixtures.start_child(child, env, {})
  child.lua([[
    _G.updated = 0
    vim.api.nvim_create_autocmd("User", {
      pattern = "AwesomeIndexUpdated",
      callback = function()
        _G.updated = _G.updated + 1
      end,
    })
    require("awesome").refresh()
  ]])
  MiniTest.expect.equality(wait(child), true)
  MiniTest.expect.equality(child.lua_get([[_G.updated]]), 1)
  local idx = child.lua_get([[require("awesome").index()]])
  MiniTest.expect.equality(#idx.lists, 2)
  local ids = {}
  for _, l in ipairs(idx.lists) do
    table.insert(ids, l.id)
  end
  table.sort(ids)
  MiniTest.expect.equality(ids, { "gh:mipmip/awesome-nix", "gh:mipmip/awesome-vim" })
  local nix = child.lua_get(
    [[require("awesome.core.index").find_list(require("awesome").index(), "gh:mipmip/awesome-nix")]]
  )
  MiniTest.expect.equality(nix.cloned, true)
  MiniTest.expect.equality(nix.title, "Awesome Fixture")
  MiniTest.expect.equality(#nix.sections, 3)
  MiniTest.expect.equality(#nix.sections[1].entries, 3)
  local cache_file = child.lua_get([[require("awesome.core.index").path()]])
  MiniTest.expect.equality(cache_file:sub(1, #env.xdg) == env.xdg, true)
  MiniTest.expect.equality(child.lua_get(string.format([[vim.fn.filereadable(%q)]], cache_file)), 1)
  fixtures.stop_child(child, saved)
  env.cleanup()
end

T["refresh again uses pull path and does not error"] = function()
  local env = make_fixture_env(nil)
  local child = MiniTest.new_child_neovim()
  local saved = fixtures.start_child(child, env, {})
  child.lua([[require("awesome").refresh()]])
  MiniTest.expect.equality(wait(child), true)
  child.lua([[
    require("awesome").reload()
    _G.err = nil
    require("awesome").refresh(function(err)
      _G.err = err
    end)
  ]])
  MiniTest.expect.equality(wait(child), true)
  MiniTest.expect.equality(child.lua_get([[_G.err == nil]]), true)
  fixtures.stop_child(child, saved)
  env.cleanup()
end

T["auto_clone off indexes uncloned list without sections"] = function()
  local env = make_fixture_env(nil)
  local child = MiniTest.new_child_neovim()
  local saved = fixtures.start_child(child, env, { auto_clone = false })
  child.lua([[require("awesome").refresh()]])
  wait(child)
  local nix = child.lua_get(
    [[require("awesome.core.index").find_list(require("awesome").index(), "gh:mipmip/awesome-nix")]]
  )
  MiniTest.expect.equality(nix.cloned, false)
  MiniTest.expect.equality(#nix.sections, 0)
  MiniTest.expect.equality(vim.fn.isdirectory(env.home .. "/gh.mipmip/awesome-nix"), 0)
  fixtures.stop_child(child, saved)
  env.cleanup()
end

T["stale index triggers refresh, fresh does not"] = function()
  local env = make_fixture_env(nil)
  local child = MiniTest.new_child_neovim()
  local saved = fixtures.start_child(child, env, {})
  child.lua([[
    local index = require("awesome.core.index")
    local p = index.path()
    vim.fn.mkdir(vim.fn.fnamemodify(p, ":h"), "p")
    vim.fn.writefile({ vim.fn.json_encode({
      version = 1,
      lists = {},
      generated_at = os.date("!%Y-%m-%dT%H:%M:%SZ", os.time() - 2 * 86400),
    }) }, p)
    _G.stale = require("awesome").refresh_if_stale()
  ]])
  MiniTest.expect.equality(child.lua_get([[_G.stale]]), true)
  wait(child)
  child.lua([[
    require("awesome").reload()
    _G.stale2 = require("awesome").refresh_if_stale()
  ]])
  MiniTest.expect.equality(child.lua_get([[_G.stale2]]), false)
  fixtures.stop_child(child, saved)
  env.cleanup()
end

T["dirty list is indexed, not pulled, no error"] = function()
  local env = make_fixture_env(nil)
  local child = MiniTest.new_child_neovim()
  local saved = fixtures.start_child(child, env, {})
  child.lua([[require("awesome").refresh()]])
  wait(child)
  local p = env.home .. "/gh.mipmip/awesome-nix"
  vim.fn.writefile({ "local edit" }, p .. "/LOCAL.md")
  child.lua([[
    require("awesome").reload()
    _G.err = "unset"
    require("awesome").refresh(function(err)
      _G.err = err
    end)
  ]])
  wait(child)
  MiniTest.expect.equality(child.lua_get([[_G.err == nil]]), true)
  MiniTest.expect.equality(vim.fn.filereadable(p .. "/LOCAL.md"), 1)
  fixtures.stop_child(child, saved)
  env.cleanup()
end

return T
