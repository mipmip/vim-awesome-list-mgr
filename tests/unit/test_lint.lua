local T = MiniTest.new_set()
local lint = require("awesome.core.lint")
local eq = MiniTest.expect.equality
local lines = {
  "# A",
  "## Contents",
  "- [Old](#old)",
  "#### Section",
  "- [Z](https://a) - lowercase",
  "- [a](https://a) - Correct.",
  "- broken",
}
for _, id in ipairs({ "format", "capital", "period", "order", "duplicate", "heading", "toc" }) do
  T["detect and disable " .. id] = function()
    local function has(disable)
      for _, issue in ipairs(lint.check(lines, disable)) do
        if issue.id == id then
          return true
        end
      end
      return false
    end
    eq(has(), true)
    eq(has({ id }), false)
  end
end
return T
