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
return T
