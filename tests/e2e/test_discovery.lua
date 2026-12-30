local fixtures = require("helpers.fixtures")
local http = require("awesome.core.http")

local T = MiniTest.new_set()

T["child discovers and merges with registry lists"] = function()
  local env = fixtures.make_env()
  fixtures.make_registry(
    env,
    table.concat({
      "version: 1",
      "lists:",
      "  - repo: gh:mipmip/awesome-explicit",
      "discovery:",
      "  - provider: gh",
      "    owner: mipmip",
      "    topics: [awesome-list]",
      "exclude: []",
    }, "\n")
  )
  local child = MiniTest.new_child_neovim()
  local saved = fixtures.start_child(child, env, {})
  child.lua([[
    require("awesome.core.http").transport = require("helpers.fixtures").canned({
      ["GET https://api.github.com/users/mipmip"] = {
        status = 200,
        body = vim.fn.json_encode({ type = "User" }),
        headers = {},
      },
      ["GET https://api.github.com/users/mipmip/repos?per_page=100&page=1"] = {
        status = 200,
        body = vim.fn.json_encode({
          { name = "awesome-nix", topics = { "awesome-list" } },
          { name = "dotfiles", topics = {} },
        }),
        headers = {},
      },
    })
  ]])
  local result = child.lua_get([[require("awesome").discover()]])
  local ids = {}
  for _, e in ipairs(result.lists) do
    table.insert(ids, e.repo)
  end
  table.sort(ids)
  MiniTest.expect.equality(ids, { "gh:mipmip/awesome-explicit", "gh:mipmip/awesome-nix" })
  MiniTest.expect.equality(result.partial, false)
  fixtures.stop_child(child, saved)
  env.cleanup()
end

return T
