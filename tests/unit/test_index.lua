local index = require("awesome.core.index")
local fixtures = require("helpers.fixtures")

local T = MiniTest.new_set()

local env = nil

T = MiniTest.new_set({
  hooks = {
    pre_case = function()
      env = fixtures.make_env()
      vim.env.XDG_CACHE_HOME = env.xdg .. "/cache"
    end,
    post_case = function()
      vim.env.XDG_CACHE_HOME = nil
      if env then
        env.cleanup()
        env = nil
      end
    end,
  },
})

T["save/load roundtrip"] = function()
  local idx = { lists = { { id = "gh:mipmip/awesome-nix", title = "Awesome Nix", sections = {} } } }
  index.save(idx)
  local loaded = index.load()
  MiniTest.expect.equality(loaded.version, 1)
  MiniTest.expect.equality(loaded.lists[1].id, "gh:mipmip/awesome-nix")
  MiniTest.expect.equality(loaded.generated_at:match("^%d%d%d%d%-%d%d%-%d%dT") ~= nil, true)
end

T["missing file returns nil"] = function()
  MiniTest.expect.equality(index.load(), nil)
end

T["corrupt file returns nil"] = function()
  local p = index.path()
  vim.fn.mkdir(vim.fn.fnamemodify(p, ":h"), "p")
  vim.fn.writefile({ "not json" }, p)
  MiniTest.expect.equality(index.load(), nil)
end

T["wrong version returns nil"] = function()
  local p = index.path()
  vim.fn.mkdir(vim.fn.fnamemodify(p, ":h"), "p")
  vim.fn.writefile({ vim.fn.json_encode({ version = 99, lists = {} }) }, p)
  MiniTest.expect.equality(index.load(), nil)
end

T["build_list parses cloned repo"] = function()
  local bare = fixtures.make_list_remote(env, "awesome-nix")
  local resolved = {
    id = "gh:mipmip/awesome-nix",
    path = env.home .. "/gh.mipmip/awesome-nix",
    url = "file://" .. bare,
    vcs = "git",
    ref = { repo = "awesome-nix" },
  }
  require("awesome.core.vcs").clone(resolved)
  local list = index.build_list(resolved)
  MiniTest.expect.equality(list.cloned, true)
  MiniTest.expect.equality(list.title, "Awesome Fixture")
  MiniTest.expect.equality(#list.sections, 3)
  MiniTest.expect.equality(#list.sections[1].entries, 3)
end

T["build_list uncloned has no sections"] = function()
  local resolved = {
    id = "gh:mipmip/nope",
    path = env.home .. "/gh.mipmip/nope",
    vcs = "git",
    ref = { repo = "nope" },
  }
  local list = index.build_list(resolved)
  MiniTest.expect.equality(list.cloned, false)
  MiniTest.expect.equality(list.sections, {})
  MiniTest.expect.equality(list.title, "nope")
end

T["flat_items covers lists, sections, entries"] = function()
  local idx = {
    lists = {
      {
        id = "gh:mipmip/awesome-nix",
        title = "Awesome Nix",
        path = "/x",
        sections = {
          {
            title = "Tools",
            level = 2,
            line = 5,
            parent = nil,
            entries = { { name = "nixfmt", url = "u", desc = "d", line = 7 } },
          },
        },
      },
    },
  }
  local items = index.flat_items(idx)
  MiniTest.expect.equality(#items, 3)
  MiniTest.expect.equality(items[1].kind, "list")
  MiniTest.expect.equality(items[2].kind, "section")
  MiniTest.expect.equality(items[3].kind, "entry")
  MiniTest.expect.equality(items[3].text:match("nixfmt") ~= nil, true)
  MiniTest.expect.equality(items[3].line, 7)
end

return T
