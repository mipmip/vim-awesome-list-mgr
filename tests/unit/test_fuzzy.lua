local fuzzy = require("awesome.core.fuzzy")

local T = MiniTest.new_set()

local function texts(items)
  local out = {}
  for _, it in ipairs(items) do
    table.insert(out, it)
  end
  return out
end

T["ranks matches, excludes non-matches"] = function()
  local items = { "vim", "nixfmt", "nix search" }
  local out = fuzzy.rank("nix", items, function(x)
    return x
  end, 10)
  MiniTest.expect.equality(texts(out), { "nixfmt", "nix search" })
end

T["empty query returns first items"] = function()
  local items = { "a", "b", "c" }
  local out = fuzzy.rank("", items, function(x)
    return x
  end, 2)
  MiniTest.expect.equality(texts(out), { "a", "b" })
end

T["limit is honored"] = function()
  local items = {}
  for i = 1, 100 do
    table.insert(items, "nix item " .. i)
  end
  local out = fuzzy.rank("nix", items, function(x)
    return x
  end, 5)
  MiniTest.expect.equality(#out, 5)
end

T["case insensitive"] = function()
  local out = fuzzy.rank("NIXFMT", { "nixfmt", "vim" }, function(x)
    return x
  end, 10)
  MiniTest.expect.equality(out[1], "nixfmt")
end

return T
