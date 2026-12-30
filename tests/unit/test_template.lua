local template = require("awesome.core.template")

local T = MiniTest.new_set()

local data = {
  BaseDir = "/home/pim",
  Provider = "github-mipmip",
  Type = "github",
  Short = "gh",
  Host = "github.com",
  Owner = "TechNative-B-V",
  OwnerLower = "technative-b-v",
  Repo = "Foo",
  RepoLower = "foo",
}

T["renders all fields"] = function()
  local out = template.render("{{.BaseDir}}/{{.Short}}.{{.OwnerLower}}/{{.Repo}}", data)
  MiniTest.expect.equality(out, "/home/pim/gh.technative-b-v/Foo")
end

T["repeated fields"] = function()
  local out = template.render("{{.Repo}}/{{.RepoLower}}", data)
  MiniTest.expect.equality(out, "Foo/foo")
end

T["unknown field errors"] = function()
  local ok, err = pcall(template.render, "{{.Bogus}}", data)
  MiniTest.expect.equality(ok, false)
  MiniTest.expect.equality(err:match("Bogus") ~= nil, true)
end

T["unsupported action errors"] = function()
  local ok, err = pcall(template.render, "{{range .}}", data)
  MiniTest.expect.equality(ok, false)
  MiniTest.expect.equality(err:match("unsupported") ~= nil, true)
end

return T
