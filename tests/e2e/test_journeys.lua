local fixtures = require("helpers.fixtures")
local eq = MiniTest.expect.equality
local T = MiniTest.new_set()
local id = "gh:mipmip/awesome-nix"
local function wait(child)
  eq(
    child.lua_get([[vim.wait(15000,function()
 return require("awesome").index()~=nil and require("awesome.core.jobs").active_count()==0
 end,15)]]),
    true
  )
end

local function journey(name, run, registry, files)
  T[name] = function()
    local env = fixtures.make_env()
    fixtures.make_registry(env, registry)
    local bare = fixtures.make_list_remote(env, "awesome-nix", files)
    local child = MiniTest.new_child_neovim()
    local saved = fixtures.start_child(child, env, {})
    local ok, err = pcall(function()
      wait(child)
      run(child, env, bare)
    end)
    fixtures.stop_child(child, saved)
    env.cleanup()
    if not ok then
      error(err)
    end
  end
end

journey("first setup clones registry and list", function(child, env)
  local base = env.home .. "/gh.mipmip/"
  eq(vim.fn.filereadable(base .. "awesome-registry/registry.yaml"), 1)
  eq(vim.fn.filereadable(base .. "awesome-nix/README.md"), 1)
  eq(child.lua_get([[require("awesome").index().lists[1].id]]), id)
end)

local function jumped(child)
  eq(child.api.nvim_win_get_cursor(0)[1], 13)
  eq(child.api.nvim_get_current_line():find("nixfmt") ~= nil, true)
end

journey("browse and jump", function(child)
  child.cmd("Awesome")
  child.type_keys("j", "o", "j", "<CR>")
  jumped(child)
end)
journey("search and jump", function(child)
  child.cmd("Awesome search nixfmt")
  child.type_keys("<CR>")
  jumped(child)
end)

journey("add lint commit push", function(child, env, bare)
  child.lua([[
 local answers={"Alpha","https://example.com","First.","Add Alpha"}
 vim.ui.input=function(opts,cb) cb(table.remove(answers,1)) end
 ]])
  child.cmd("Awesome")
  child.type_keys("j", "a")
  child.cmd("write")
  child.cmd("Awesome lint")
  eq(#child.fn.getqflist(), 0)
  child.cmd("Awesome commit")
  wait(child)
  child.cmd("Awesome push")
  wait(child)
  local remote = vim.fn.system({ "git", "-C", bare, "show", "main:README.md" })
  eq(remote:find("[Alpha](https://example.com)", 1, true) ~= nil, true)
end, nil, { ["README.md"] = "# Demo\n\n## Tools\n" })
journey(
  "discovery adds new list on refresh",
  function(child, env)
    eq(child.lua_get([[#require("awesome").index().lists]]), 1)
    fixtures.make_list_remote(env, "awesome-new")
    child.lua([[
 require("awesome.core.http").transport=require("helpers.fixtures").canned({
 ["GET https://api.github.com/users/mipmip"]={status=200,headers={},body='{"type":"User"}'},
 ["GET https://api.github.com/users/mipmip/repos?per_page=100&page=1"]={status=200,headers={},body='[{"name":"awesome-new"}]'}
 })
 require("awesome").refresh()
 ]])
    wait(child)
    eq(child.lua_get([[#require("awesome").index().lists]]), 2)
    eq(vim.fn.filereadable(env.home .. "/gh.mipmip/awesome-new/README.md"), 1)
  end,
  fixtures.default_registry_yaml:gsub(
    "discovery: %[%]",
    "discovery:\n  - provider: gh\n    owner: mipmip\n    name_glob: 'awesome-*'"
  ),
  nil
)

journey("dirty list is not pulled", function(child, env)
  local file = env.home .. "/gh.mipmip/awesome-nix/README.md"
  vim.fn.writefile({ "# Local" }, file)
  child.lua([[
 local system=vim.system
 _G.pulled=false
 vim.system=function(cmd,opts,...)
 if cmd[2]=="pull" and opts.cwd:match("awesome%-nix$") then _G.pulled=true end
 return system(cmd,opts,...)
 end
 require("awesome").refresh()
 ]])
  wait(child)
  eq(child.lua_get("_G.pulled"), false)
  eq(vim.fn.readfile(file), { "# Local" })
end)

journey("timer refreshes a stale index", function(child)
  child.lua([[
 local index=require("awesome.core.index")
 local idx=index.load()
 idx.generated_at="2000-01-01T00:00:00Z"
 vim.fn.writefile({vim.fn.json_encode(idx)},index.path())
 local timer=require("awesome.core.refresh")._timer
 timer:set_repeat(100)
 timer:again()
 ]])
  eq(
    child.lua_get(
      [[vim.wait(5000,function() return require("awesome").index().generated_at:sub(1,4)~="2000" end,20)]]
    ),
    true
  )
end)
return T
