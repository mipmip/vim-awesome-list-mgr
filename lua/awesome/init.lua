local config = require("awesome.core.config")
local command = require("awesome.command")
local util = require("awesome.util")

local M = {
  config = nil,
}

function M.setup(opts)
  M.config = config.setup(opts)
  return M.config
end

function M.init()
  if M.config == nil then
    M.config = config.setup({})
  end
  command.register("panel", {
    run = function()
      util.notify("the side panel is not built yet (milestone 04)", vim.log.levels.WARN)
    end,
  })
  command.setup_user_command()
end

return M
