local parser = require("awesome.core.parser")
local fixtures = require("helpers.fixtures")

local T = MiniTest.new_set()

local function names(entries)
  local out = {}
  for _, e in ipairs(entries) do
    table.insert(out, e.name)
  end
  return out
end

T["fixture README structure"] = function()
  local r = parser.parse(fixtures.default_readme, "fallback")
  MiniTest.expect.equality(r.title, "Awesome Fixture")
  MiniTest.expect.equality(#r.sections, 3)
  MiniTest.expect.equality(r.sections[1].title, "Tools")
  MiniTest.expect.equality(r.sections[1].level, 2)
  MiniTest.expect.equality(r.sections[1].line, 11)
  MiniTest.expect.equality(names(r.sections[1].entries), { "nixfmt", "alejandra", "statix" })
  MiniTest.expect.equality(r.sections[2].title, "Libraries")
  MiniTest.expect.equality(
    names(r.sections[2].entries),
    { "flake-parts", "nested", "home-manager" }
  )
  MiniTest.expect.equality(r.sections[1].entries[1].url, "https://github.com/nix-community/nixfmt")
  MiniTest.expect.equality(r.sections[1].entries[1].desc, "Formatter for Nix.")
  MiniTest.expect.equality(r.sections[1].entries[1].line, 13)
  for _, s in ipairs(r.sections) do
    for _, e in ipairs(s.entries) do
      MiniTest.expect.equality(e.name ~= "Not An Entry", true)
    end
  end
end

T["entry variants"] = function()
  local text = table.concat({
    "# T",
    "## S",
    "- [A](https://a) - Desc.",
    "* [B](https://b) — Other.",
    "- [C](https://c)",
  }, "\n")
  local r = parser.parse(text)
  local e = r.sections[1].entries
  MiniTest.expect.equality(#e, 3)
  MiniTest.expect.equality(e[1].desc, "Desc.")
  MiniTest.expect.equality(e[2].desc, "Other.")
  MiniTest.expect.equality(e[3].desc, "")
  MiniTest.expect.equality(e[3].url, "https://c")
end

T["heading parents"] = function()
  local r = parser.parse("# T\n## A\n### A1\n## B\n")
  MiniTest.expect.equality(#r.sections, 3)
  MiniTest.expect.equality(r.sections[2].parent, 1)
  MiniTest.expect.equality(r.sections[1].parent, nil)
end

T["code blocks and html comments ignored"] = function()
  local text = table.concat({
    "# T",
    "## S",
    "```markdown",
    "- [X](u) - d",
    "```",
    "<!-- - [Y](u) - d -->",
    "- [Z](u) - real",
  }, "\n")
  local r = parser.parse(text)
  MiniTest.expect.equality(names(r.sections[1].entries), { "Z" })
end

T["title fallback"] = function()
  local r = parser.parse("## No H1\n- [A](u) - d\n", "awesome-x")
  MiniTest.expect.equality(r.title, "awesome-x")
end

T["contents section skipped"] = function()
  local r = parser.parse("# T\n## Contents\n- [A](#a)\n## Real\n- [B](u) - d\n")
  MiniTest.expect.equality(#r.sections, 1)
  MiniTest.expect.equality(r.sections[1].title, "Real")
end

T["5000 entries under 100ms"] = function()
  local parts = { "# Big", "## S" }
  for i = 1, 5000 do
    table.insert(parts, ("- [Item %d](https://example.com/%d) - Desc %d."):format(i, i, i))
  end
  local text = table.concat(parts, "\n")
  local start = vim.loop.now()
  local r = parser.parse(text)
  local elapsed = vim.loop.now() - start
  MiniTest.expect.equality(#r.sections[1].entries, 5000)
  MiniTest.expect.equality(elapsed < 100, true)
end

return T
