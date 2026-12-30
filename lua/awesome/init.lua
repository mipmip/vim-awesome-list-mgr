local config = require("awesome.core.config")
local hip = require("awesome.core.hip")
local command = require("awesome.command")
local util = require("awesome.util")

local M = {
  config = nil,
  _hip = nil,
}

function M.hip()
  if M._hip == nil then
    M._hip = hip.load(M.config)
  end
  return M._hip
end

function M.resolve(ref_str)
  return hip.resolve(M.hip(), ref_str, { clone_url_template = M.config.clone_url_template })
end

function M.reload()
  M._hip = nil
end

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
