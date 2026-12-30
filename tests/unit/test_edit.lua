local edit = require("awesome.core.edit")
local T = MiniTest.new_set()
local eq = MiniTest.expect.equality
T["preserves style and inserts alphabetically"] = function()
  local lines = { "## A", "* [Z](https://z) - Last." }
  local e = { name = "b", url = "https://b", desc = "New." }
  eq(edit.insert(lines, { line = 1, entries = { { line = 2, name = "Z" } } }, e), 2)
  eq(lines[2], "* [b](https://b) - New.")
  e.name = "B"
  edit.replace(lines, { line = 2 }, e)
  eq(lines[2], "* [B](https://b) - New.")
  edit.delete(lines, { line = 2 })
  eq(#lines, 2)
  e.url = "bad"
  eq(edit.format(e), nil)
  e.name = ""
  e.url = "https://b"
  eq(edit.format(e), nil)
end
T["sort and move keep nested bullets"] = function()
  local lines = { "## Test", "- [z](z)", "  - [child](c)", "- [A](a)", "## Other" }
  local function parse()
    return require("awesome.core.parser").parse(table.concat(lines, "\n")).sections
  end
  edit.sort(lines, parse()[1])
  eq(lines[2], "- [A](a)")
  eq(lines[4], "  - [child](c)")
  edit.move(lines, parse()[1].entries[2], parse()[2])
  eq(lines, { "## Test", "- [A](a)", "## Other", "- [z](z)", "  - [child](c)" })
end
return T
