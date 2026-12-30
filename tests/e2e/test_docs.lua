local fixtures = require("helpers.fixtures")
local T = MiniTest.new_set()
T["alpha help covers every command and builds tags"] = function()
  local env = fixtures.make_env()
  fixtures.make_registry(env)
  fixtures.make_list_remote(env, "awesome-nix")
  local child = MiniTest.new_child_neovim()
  local saved = fixtures.start_child(child, env, {})
  local commands = child.lua_get([[vim.tbl_keys(require("awesome.command").subcommands)]])
  local help = vim.fn.readfile("doc/awesome.txt")
  vim.fn.writefile(help, env.root .. "/awesome.txt")
  vim.cmd("helptags " .. vim.fn.fnameescape(env.root))
  MiniTest.expect.equality(vim.fn.filereadable(env.root .. "/tags"), 1)
  for _, cmd in ipairs(commands) do
    MiniTest.expect.equality(
      table.concat(help, "\n"):match("\n:Awesome " .. cmd .. "%s") ~= nil,
      true
    )
  end
  fixtures.stop_child(child, saved)
  env.cleanup()
end
T["example registry validates"] = function()
  local registry = require("awesome.core.registry")
  local parsed =
    registry.validate(registry.load_file("examples/awesome-registry/registry.yaml"), { gh = true })
  MiniTest.expect.equality(parsed.lists[1].repo, "gh:mipmip/awesome-nix")
end
T["custom README is indexed on demand"] = function()
  local env = fixtures.make_env()
  fixtures.make_registry(
    env,
    "version: 1\nlists:\n  - repo: gh:mipmip/awesome-nix\n    readme: LIST.md\n"
  )
  fixtures.make_list_remote(env, "awesome-nix", { ["LIST.md"] = fixtures.default_readme })
  local child = MiniTest.new_child_neovim()
  local saved = fixtures.start_child(child, env, { auto_clone = false })
  child.cmd("Awesome switch gh:mipmip/awesome-nix")
  MiniTest.expect.equality(
    child.api.nvim_buf_get_name(0),
    env.home .. "/gh.mipmip/awesome-nix/LIST.md"
  )
  MiniTest.expect.equality(child.lua_get([[require("awesome").index().lists[1].cloned]]), true)
  fixtures.stop_child(child, saved)
  env.cleanup()
end
return T
