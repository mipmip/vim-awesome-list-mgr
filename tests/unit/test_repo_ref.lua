local repo_ref = require("awesome.core.repo_ref")

local T = MiniTest.new_set()

T["parse and format roundtrip"] = function()
  local ref = repo_ref.parse("gh:mipmip/awesome-nix")
  MiniTest.expect.equality(ref.short, "gh")
  MiniTest.expect.equality(ref.owner, "mipmip")
  MiniTest.expect.equality(ref.repo, "awesome-nix")
  MiniTest.expect.equality(repo_ref.format(ref), "gh:mipmip/awesome-nix")
end

T["invalid refs error"] = function()
  for _, s in ipairs({ "gh:mipmip", "gh:", ":a/b", "gh:a/b/c", "gh:a/", 42, "" }) do
    local ok = pcall(repo_ref.parse, s)
    MiniTest.expect.equality(ok, false)
  end
end

return T
