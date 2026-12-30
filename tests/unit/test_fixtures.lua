local fixtures = require("helpers.fixtures")

local env = nil

local T = MiniTest.new_set({
  hooks = {
    pre_case = function()
      env = fixtures.make_env()
    end,
    post_case = function()
      if env then
        env.cleanup()
        env = nil
      end
    end,
  },
})

local function expect_match(s, pat)
  MiniTest.expect.equality(s:match(pat) ~= nil, true)
end

T["make_env layout"] = function()
  MiniTest.expect.equality(vim.fn.isdirectory(env.home), 1)
  MiniTest.expect.equality(vim.fn.isdirectory(env.remotes), 1)
  MiniTest.expect.equality(vim.fn.filereadable(env.hip_config), 1)
  local content = table.concat(vim.fn.readfile(env.hip_config), "\n")
  expect_match(content, "base_dir:")
  expect_match(content, "short: gh")
  expect_match(content, "short: cb")
  expect_match(content, "short: gl")
end

T["make_env cleanup removes the root"] = function()
  local root = env.root
  env.cleanup()
  MiniTest.expect.equality(vim.fn.isdirectory(root), 0)
  env = nil
end

T["make_list_remote creates a bare repo with content"] = function()
  local bare = fixtures.make_list_remote(env, "awesome-nix")
  MiniTest.expect.equality(bare, env.remotes .. "/awesome-nix.git")
  local out =
    vim.fn.system("git -C " .. vim.fn.shellescape(bare) .. " rev-parse --is-bare-repository")
  MiniTest.expect.equality(vim.trim(out), "true")
  local readme = vim.fn.system("git -C " .. vim.fn.shellescape(bare) .. " show main:README.md")
  expect_match(readme, "# Awesome Fixture")
  expect_match(readme, "## Tools")
  local count = 0
  for _ in readme:gmatch("%- %[") do
    count = count + 1
  end
  MiniTest.expect.equality(count >= 6, true)
end

T["make_registry stores registry.yaml"] = function()
  local bare = fixtures.make_registry(env, "version: 1\nlists: []\n")
  local out = vim.fn.system("git -C " .. vim.fn.shellescape(bare) .. " show main:registry.yaml")
  expect_match(out, "version: 1")
end

T["start_child uses the fixture HOME"] = function()
  fixtures.make_registry(env, nil)
  local child = MiniTest.new_child_neovim()
  local saved = fixtures.start_child(child, env, { max_jobs = 2 })
  local cache = child.lua_get([[vim.fn.stdpath("cache")]])
  MiniTest.expect.equality(cache:sub(1, #env.xdg) == env.xdg, true)
  MiniTest.expect.equality(child.lua_get([[vim.env.HOME]]), env.home)
  MiniTest.expect.equality(
    child.lua_get([[require("awesome").config.registry]]),
    "gh:mipmip/awesome-registry"
  )
  MiniTest.expect.equality(child.lua_get([[require("awesome").config.max_jobs]]), 2)
  fixtures.stop_child(child, saved)
  MiniTest.expect.equality(vim.env.HOME, saved.HOME)
end

T["http server answers documented status codes"] = function()
  local srv = fixtures.start_http_server()
  local function status(path)
    local out = vim.fn.system("curl -s -o /dev/null -w %{http_code} " .. srv.url .. path)
    return vim.trim(out)
  end
  MiniTest.expect.equality(status("/ok"), "200")
  MiniTest.expect.equality(status("/missing"), "404")
  MiniTest.expect.equality(status("/teapot"), "418")
  MiniTest.expect.equality(status("/redirect"), "302")
  MiniTest.expect.equality(status("/nope"), "404")
  local head = vim.fn.system("curl -s -I -o /dev/null -w %{http_code} " .. srv.url .. "/ok")
  MiniTest.expect.equality(vim.trim(head), "200")
  srv.stop()
  vim.wait(300)
  vim.fn.system("curl -s -m 2 -o /dev/null " .. srv.url .. "/ok")
  MiniTest.expect.equality(vim.v.shell_error ~= 0, true)
end

T["canned transport hit and miss"] = function()
  local c = fixtures.canned({ ["GET https://a.example"] = { status = 200, body = "x" } })
  MiniTest.expect.equality(c.request("GET", "https://a.example").status, 200)
  local ok, err = pcall(c.request, "GET", "https://b.example")
  MiniTest.expect.equality(ok, false)
  expect_match(err, "https://b%.example")
end

return T
