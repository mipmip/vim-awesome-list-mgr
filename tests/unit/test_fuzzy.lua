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

T["rank_pos returns matched positions"] = function()
  local out = fuzzy.rank_pos("nix", { "nixfmt", "vim" }, function(x)
    return x
  end, 10)
  MiniTest.expect.equality(#out, 1)
  MiniTest.expect.equality(out[1].item, "nixfmt")
  MiniTest.expect.equality(out[1].positions, { 0, 1, 2 })
end

T["20k items rank under 50 ms"] = function()
  local items = {}
  for i = 1, 20000 do
    table.insert(items, "list / section / entry number " .. i .. " with some description text")
  end
  local t0 = vim.uv.hrtime()
  local out = fuzzy.rank("entry number 199", items, function(x)
    return x
  end, 100)
  local ms = (vim.uv.hrtime() - t0) / 1e6
  MiniTest.expect.equality(#out > 0, true)
  if vim.env.AWESOME_COVERAGE ~= "1" then
    MiniTest.expect.equality(ms < 50, true)
  end
end

return T
