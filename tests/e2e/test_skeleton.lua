local T = MiniTest.new_set()

local function expect_match(s, pat)
  MiniTest.expect.equality(s:match(pat) ~= nil, true)
end

local child = MiniTest.new_child_neovim()

local function start()
  child.restart({ "-u", "tests/minimal_init.lua" })
  child.lua([[require("awesome").init()]])
end

T["setup and command in child nvim"] = function()
  start()
  MiniTest.expect.equality(
    child.lua_get([[require("awesome").setup({}).registry]]),
    "gh:mipmip/awesome-registry"
  )
  child.cmd("Awesome")
  child.cmd("Awesome panel")
  local ok = child.lua_get([[pcall(vim.cmd, "Awesome bogus")]])
  MiniTest.expect.equality(ok, false)
end

T["health collect reports tools"] = function()
  start()
  local lines = child.lua_get([[require("awesome.health").collect()]])
  local joined = table.concat(lines, "\n")
  expect_match(joined, "Neovim: %d+%.%d+")
  expect_match(joined, "git: found")
  expect_match(joined, "hip config:")
end

T["checkhealth awesome runs"] = function()
  start()
  child.cmd("checkhealth awesome")
  local buf = child.api.nvim_get_current_buf()
  local text = table.concat(child.api.nvim_buf_get_lines(buf, 0, -1, false), "\n")
  expect_match(text, "awesome.nvim")
  expect_match(text, "Neovim")
end

T["every subcommand is documented in doc/awesome.txt"] = function()
  start()
  local names = child.lua_get(
    [[(function() local t = {} for n in pairs(require("awesome.command").subcommands) do t[#t+1] = n end return t end)()]]
  )
  local doc = child.fn.readfile("doc/awesome.txt")
  local text = table.concat(doc, "\n")
  for _, name in ipairs(names) do
    expect_match(text, ":Awesome " .. name)
  end
end

T.after_all = function()
  child.stop()
end

return T
