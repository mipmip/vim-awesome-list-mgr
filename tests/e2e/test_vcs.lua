local fixtures = require("helpers.fixtures")

local T = MiniTest.new_set()

T["child clones a list asynchronously and reports status"] = function()
  local env = fixtures.make_env()
  fixtures.make_registry(env, nil)
  fixtures.make_list_remote(env, "awesome-nix")
  local child = MiniTest.new_child_neovim()
  local saved = fixtures.start_child(child, env, {})
  MiniTest.expect.equality(child.lua_get([[require("awesome.core.jobs").wait_all(30000)]]), true)
  child.lua([[
    _G.done = nil
    local resolved = require("awesome").resolve("gh:mipmip/awesome-nix")
    require("awesome.core.vcs").clone(resolved, function(err, res)
      _G.done = { err = err, code = res and res.code }
    end)
  ]])
  local ok = child.lua_get([[require("awesome.core.jobs").wait_all(15000)]])
  MiniTest.expect.equality(ok, true)
  local done = child.lua_get([[_G.done]])
  MiniTest.expect.equality(done.err == nil or done.err == vim.NIL, true)
  MiniTest.expect.equality(done.code, 0)
  local st = child.lua_get(
    [[require("awesome.core.vcs").status(require("awesome").resolve("gh:mipmip/awesome-nix").path)]]
  )
  MiniTest.expect.equality(st, "clean")
  local readme = child.lua_get(
    [[vim.fn.filereadable(require("awesome").resolve("gh:mipmip/awesome-nix").path .. "/README.md")]]
  )
  MiniTest.expect.equality(readme, 1)
  fixtures.stop_child(child, saved)
  env.cleanup()
end

for _, vcs in ipairs({ "git", "jj" }) do
  T[vcs .. " panel commit and push"] = function()
    local env = fixtures.make_env()
    fixtures.make_registry(env)
    local bare = fixtures.make_list_remote(env, "awesome-nix")
    vim.fn.writefile({ "clone_vcs: " .. vcs }, env.hip_config, "a")
    local child = MiniTest.new_child_neovim()
    local saved = fixtures.start_child(child, env, {})
    local function wait()
      MiniTest.expect.equality(
        child.lua_get([[require("awesome.core.jobs").wait_all(15000)]]),
        true
      )
    end
    wait()
    child.cmd("Awesome switch gh:mipmip/awesome-nix")
    child.api.nvim_buf_set_lines(0, 0, 1, false, { "# Updated" })
    child.cmd("write")
    child.cmd("tabprevious")
    child.cmd("Awesome")
    child.lua([[vim.ui.input=function(opts,cb) cb("Panel update") end]])
    child.type_keys("c")
    wait()
    child.type_keys("p")
    wait()
    MiniTest.expect.equality(
      vim.trim(vim.fn.system({ "git", "-C", bare, "log", "main", "-1", "--format=%s" })),
      "Panel update"
    )
    fixtures.stop_child(child, saved)
    env.cleanup()
  end
end
return T
