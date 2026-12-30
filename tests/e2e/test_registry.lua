local fixtures = require("helpers.fixtures")

local T = MiniTest.new_set()

T["child clones and reads the fixture registry"] = function()
  local env = fixtures.make_env()
  fixtures.make_registry(env, nil)
  fixtures.make_list_remote(env, "awesome-nix")
  local child = MiniTest.new_child_neovim()
  local saved = fixtures.start_child(child, env, {})
  local reg = child.lua_get([[require("awesome").registry()]])
  local reg_path = env.home .. "/gh.mipmip/awesome-registry"
  MiniTest.expect.equality(reg.path, reg_path)
  MiniTest.expect.equality(vim.fn.isdirectory(reg_path .. "/.git"), 1)
  MiniTest.expect.equality(vim.fn.filereadable(reg_path .. "/registry.yaml"), 1)
  MiniTest.expect.equality(#reg.lists, 1)
  MiniTest.expect.equality(reg.lists[1].repo, "gh:mipmip/awesome-nix")
  local again = child.lua_get([==[(function()
      require("awesome").reload()
      return require("awesome").registry() ~= nil
    end)()]==])
  MiniTest.expect.equality(again, true)
  fixtures.stop_child(child, saved)
  env.cleanup()
end

T["dirty registry is not pulled and does not error"] = function()
  local env = fixtures.make_env()
  fixtures.make_registry(env, nil)
  local child = MiniTest.new_child_neovim()
  local saved = fixtures.start_child(child, env, {})
  child.lua_get([[require("awesome").registry()]])
  local reg_path = env.home .. "/gh.mipmip/awesome-registry"
  vim.fn.writefile({ "dirty" }, reg_path .. "/scratch.txt")
  local ok = child.lua_get([==[(function()
        require("awesome").reload()
        return pcall(require("awesome").registry)
      end)()]==])
  MiniTest.expect.equality(ok, true)
  MiniTest.expect.equality(vim.fn.filereadable(reg_path .. "/scratch.txt"), 1)
  fixtures.stop_child(child, saved)
  env.cleanup()
end

return T
