local fixtures = require("helpers.fixtures")

local T = MiniTest.new_set()

T["child resolves refs under fixture home"] = function()
  local env = fixtures.make_env()
  local child = MiniTest.new_child_neovim()
  local saved = fixtures.start_child(child, env, {})
  local r = child.lua_get([[require("awesome").resolve("gh:mipmip/awesome-nix")]])
  MiniTest.expect.equality(r.path, env.home .. "/gh.mipmip/awesome-nix")
  MiniTest.expect.equality(r.url, "file://" .. env.remotes .. "/awesome-nix.git")
  MiniTest.expect.equality(r.vcs, "git")
  local bad = child.lua_get([[select(2, pcall(require("awesome").resolve, "zz:a/b"))]])
  MiniTest.expect.equality(bad:match("known: cb, gh, gl") ~= nil, true)
  fixtures.stop_child(child, saved)
  env.cleanup()
end

return T
