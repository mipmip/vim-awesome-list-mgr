local util = require("awesome.util")

local M = {}

function M.hip_config_path()
  local cfg = require("awesome").config
  if cfg and cfg.hip_config then
    return cfg.hip_config
  end
  local xdg = vim.env.XDG_CONFIG_HOME
  if xdg and #xdg > 0 then
    return xdg .. "/hip/config.yaml"
  end
  return vim.env.HOME .. "/.config/hip/config.yaml"
end

function M.check()
  local lines = {}
  local function add(line)
    table.insert(lines, line)
  end
  add("Neovim: " .. vim.version().major .. "." .. vim.version().minor .. "." .. vim.version().patch)
  for _, tool in ipairs({ "git", "jj", "curl" }) do
    if util.executable(tool) then
      add(tool .. ": found (" .. vim.fn.exepath(tool) .. ")")
    else
      add(tool .. ": NOT found on PATH")
    end
  end
  local hip = M.hip_config_path()
  if vim.fn.filereadable(hip) == 1 then
    add("hip config: found (" .. hip .. ")")
  else
    add("hip config: not found (expected at " .. hip .. ")")
  end
  return lines
end

local function report()
  local h = vim.health
  if h == nil then
    return
  end
  if h.start then
    h.start("awesome.nvim")
  end
  for _, line in ipairs(M.check()) do
    if line:match("NOT found") or line:match("not found") then
      if h.report_warn then
        h.report_warn(line)
      else
        h.warn(line)
      end
    else
      if h.report_info then
        h.report_info(line)
      else
        h.info(line)
      end
    end
  end
end

return { check = report, collect = M.check }
