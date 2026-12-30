if vim.version().major == 0 and vim.version().minor < 10 then
  vim.notify("awesome.nvim requires Neovim 0.10 or newer", vim.log.levels.WARN)
  return
end

require("awesome").init()
