local util = require("awesome.util")

local M = {}

M.subcommands = {}

function M.register(name, opts)
  M.subcommands[name] = opts
end

local function names()
  local out = {}
  for name in pairs(M.subcommands) do
    table.insert(out, name)
  end
  table.sort(out)
  return out
end

function M.complete(arg_lead)
  local out = {}
  for _, name in ipairs(names()) do
    if name:sub(1, #arg_lead) == arg_lead then
      table.insert(out, name)
    end
  end
  return out
end

function M.run(args)
  local sub = args and args:match("^(%S+)") or nil
  if not sub then
    if M.default then
      M.default()
      return
    end
    local list = table.concat(names(), ", ")
    util.notify("subcommands: " .. list)
    return
  end
  local cmd = M.subcommands[sub]
  if not cmd then
    util.error(
      'unknown subcommand "' .. sub .. '" (available: ' .. table.concat(names(), ", ") .. ")"
    )
  end
  cmd.run(args:sub(#sub + 2))
end

function M.setup_user_command()
  pcall(vim.api.nvim_del_user_command, "Awesome")
  vim.api.nvim_create_user_command("Awesome", function(opts)
    M.run(opts.args)
  end, {
    nargs = "*",
    complete = function(arg_lead, cmd_line)
      local sub = cmd_line:match("^%s*Awesome%s+(%S+)")
      if sub and M.subcommands[sub] and M.subcommands[sub].complete then
        return M.subcommands[sub].complete(arg_lead)
      end
      return M.complete(arg_lead)
    end,
    desc = "awesome.nvim: manage awesome lists",
  })
end

return M
