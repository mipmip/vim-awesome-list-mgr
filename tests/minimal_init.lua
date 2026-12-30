local root = vim.fn.fnamemodify(debug.getinfo(1, "S").source:sub(2), ":p:h:h")

vim.opt.runtimepath = { vim.env.VIMRUNTIME, root, vim.env.MINI_PATH }
vim.opt.swapfile = false
vim.opt.shadafile = "NONE"
vim.cmd("filetype off")
local ts_start = vim.treesitter.start
vim.treesitter.start = function(buf, lang)
  pcall(ts_start, buf, lang)
end
package.path = root .. "/tests/?.lua;" .. package.path

if vim.env.AWESOME_COVERAGE == "1" then
  local runner = require("luacov.runner")
  runner.init()
  vim.api.nvim_create_autocmd("VimLeavePre", {
    callback = function()
      runner.shutdown()
    end,
  })
end

require("mini.test").setup()
