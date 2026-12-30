local vcs = require("awesome.core.vcs")
local fixtures = require("helpers.fixtures")

local T = MiniTest.new_set()

local env = nil

local T_hooks = {
  pre_case = function()
    env = fixtures.make_env()
  end,
  post_case = function()
    if env then
      env.cleanup()
      env = nil
    end
  end,
}

T = MiniTest.new_set({ hooks = T_hooks })

local function resolve(name, vcs_kind)
  return {
    id = "gh:mipmip/" .. name,
    path = env.home .. "/gh.mipmip/" .. name,
    url = "file://" .. env.remotes .. "/" .. name .. ".git",
    vcs = vcs_kind or "git",
  }
end

local function sh(cmd)
  local out = vim.fn.system(cmd)
  assert(vim.v.shell_error == 0, cmd .. " -> " .. out)
  return out
end

T["git clone, status, pull, commit, push"] = function()
  local bare = fixtures.make_list_remote(env, "awesome-nix")
  local r = resolve("awesome-nix", "git")
  MiniTest.expect.equality(vcs.status(r.path), "not_cloned")
  vcs.clone(r)
  MiniTest.expect.equality(vcs.detect(r.path), "git")
  MiniTest.expect.equality(vcs.status(r.path), "clean")
  vim.fn.writefile({ "changed" }, r.path .. "/README.md")
  MiniTest.expect.equality(vcs.status(r.path), "dirty")
  local res = vcs.pull(r)
  MiniTest.expect.equality(res.skipped, true)
  MiniTest.expect.equality(vim.fn.readfile(r.path .. "/README.md")[1], "changed")
  vcs.commit(r.path, "edit readme")
  MiniTest.expect.equality(vcs.status(r.path), "ahead")
  vcs.push(r.path)
  local log = sh("git -C " .. vim.fn.shellescape(bare) .. " log main --format=%s")
  MiniTest.expect.equality(log:match("edit readme") ~= nil, true)
end

T["clean clone is fast-forwarded by pull"] = function()
  local bare = fixtures.make_list_remote(env, "awesome-ff")
  local r = resolve("awesome-ff", "git")
  vcs.clone(r)
  local work = env.root .. "/work2"
  sh("git clone " .. vim.fn.shellescape(bare) .. " " .. work)
  vim.fn.writefile({ "new line" }, work .. "/NEW.md")
  sh(
    "git -C "
      .. work
      .. " add -A && git -C "
      .. work
      .. " -c user.email=t@t -c user.name=t commit -m new && git -C "
      .. work
      .. " push"
  )
  vcs.pull(r)
  MiniTest.expect.equality(vim.fn.filereadable(r.path .. "/NEW.md"), 1)
end

T["jj colocated clone, status, commit, push"] = function()
  local bare = fixtures.make_list_remote(env, "awesome-jj")
  local r = resolve("awesome-jj", "jj")
  vcs.clone(r)
  MiniTest.expect.equality(vcs.detect(r.path), "jj")
  MiniTest.expect.equality(vim.fn.isdirectory(r.path .. "/.git"), 1)
  MiniTest.expect.equality(vcs.status(r.path), "clean")
  vim.fn.writefile({ "jj change" }, r.path .. "/JJ.md")
  MiniTest.expect.equality(vcs.status(r.path), "dirty")
  vcs.commit(r.path, "jj edit")
  MiniTest.expect.equality(vcs.status(r.path), "ahead")
  vcs.push(r.path)
  local log = sh("git -C " .. vim.fn.shellescape(bare) .. " log main --format=%s")
  MiniTest.expect.equality(log:match("jj edit") ~= nil, true)
end

T["clone failure carries stderr"] = function()
  local r = {
    id = "gh:mipmip/nope",
    path = env.home .. "/gh.mipmip/nope",
    url = "file:///nonexistent/nope.git",
    vcs = "git",
  }
  local ok, err = pcall(vcs.clone, r)
  MiniTest.expect.equality(ok, false)
  MiniTest.expect.equality(err:match("exit") ~= nil, true)
end

return T
