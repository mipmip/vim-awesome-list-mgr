local tree = require("awesome.core.tree")

local T = MiniTest.new_set()

local function sample_index()
  return {
    lists = {
      {
        id = "gh:mipmip/awesome-nix",
        title = "Awesome Nix",
        path = "/tmp/nix",
        cloned = true,
        sections = {
          {
            title = "Apps",
            level = 2,
            line = 5,
            parent = nil,
            entries = {
              { name = "nixfmt", url = "https://x", desc = "Formatter.", line = 6 },
              { name = "alejandra", url = "https://y", desc = "Another.", line = 7 },
            },
          },
          {
            title = "Sub",
            level = 3,
            line = 9,
            parent = 1,
            entries = {
              { name = "deep", url = "https://z", desc = nil, line = 10 },
            },
          },
        },
      },
    },
  }
end

T["lists expanded by default, sections collapsed"] = function()
  local lines = tree.build_lines(sample_index(), {}, function()
    return ""
  end)
  local kinds = {}
  for _, l in ipairs(lines) do
    table.insert(kinds, l.kind)
  end
  MiniTest.expect.equality(kinds, { "list", "section", "section" })
end

T["expanding a section shows entries with nested path"] = function()
  local lines = tree.build_lines(sample_index(), {
    ["S:gh:mipmip/awesome-nix:Apps"] = true,
  }, function()
    return "*"
  end)
  MiniTest.expect.equality(lines[1].label:match("Awesome Nix  %*") ~= nil, true)
  MiniTest.expect.equality(lines[2].label:match("Apps  %(2%)") ~= nil, true)
  MiniTest.expect.equality(lines[3].kind, "entry")
  MiniTest.expect.equality(lines[3].depth, 2)
  MiniTest.expect.equality(lines[3].label, "nixfmt - Formatter.")
end

T["nested section path uses parent title"] = function()
  local lines = tree.build_lines(sample_index(), {
    ["S:gh:mipmip/awesome-nix:Apps > Sub"] = true,
  }, function()
    return ""
  end)
  local labels = {}
  for _, l in ipairs(lines) do
    table.insert(labels, l.label)
  end
  MiniTest.expect.equality(labels[3]:match("Apps > Sub  %(1%)") ~= nil, true)
end

T["find_line and list_of_line"] = function()
  local lines = tree.build_lines(sample_index(), {}, function()
    return "?"
  end)
  local n = tree.find_line(lines, "L:gh:mipmip/awesome-nix")
  MiniTest.expect.equality(n, 1)
  MiniTest.expect.equality(tree.find_line(lines, "nope"), nil)
  local l = tree.list_of_line(lines, 2)
  MiniTest.expect.equality(l.id, "gh:mipmip/awesome-nix")
  MiniTest.expect.equality(l.path, "/tmp/nix")
end

T["empty index yields no lines"] = function()
  MiniTest.expect.equality(#tree.build_lines({ lists = {} }, {}), 0)
end

return T
