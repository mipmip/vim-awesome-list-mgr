local M = {}

function M.notify(msg, level)
  vim.notify("awesome: " .. msg, level or vim.log.levels.INFO)
end

function M.executable(name)
  return vim.fn.executable(name) == 1
end

function M.error(msg)
  error("awesome: " .. msg, 0)
end

return M
