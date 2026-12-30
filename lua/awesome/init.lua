local config = require("awesome.core.config")
local discovery = require("awesome.core.discovery")
local index = require("awesome.core.index")
local refresh = require("awesome.core.refresh")
local hip = require("awesome.core.hip")
local registry = require("awesome.core.registry")
local command = require("awesome.command")
local util = require("awesome.util")

local M = {
  config = nil,
  _hip = nil,
  _registry = nil,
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

function M.registry()
  if M._registry == nil then
    local resolved = hip.resolve(M.hip(), M.config.registry, {
      clone_url_template = M.config.clone_url_template,
    })
    local path = registry.ensure_cloned(resolved)
    local known = {}
    for _, p in ipairs(M.hip().providers) do
      known[p.short] = true
    end
    local parsed =
      registry.validate(registry.load_file(path .. "/" .. M.config.registry_file), known)
    M._registry = {
      path = path,
      refresh_interval = parsed.refresh_interval,
      lists = registry.merge(parsed.lists, {}, parsed.exclude),
      discovery = parsed.discovery,
      exclude = parsed.exclude,
    }
  end
  return M._registry
end

function M.discover()
  local reg = M.registry()
  local result = discovery.discover(reg.discovery, M.hip())
  for _, err in ipairs(result.errors) do
    util.notify("discovery failed: " .. err, vim.log.levels.WARN)
  end
  result.lists = registry.merge(reg.lists, result.lists, reg.exclude)
  result.partial = #result.errors > 0
  return result
end

function M.index()
  return index.load()
end

function M.refresh(cb)
  refresh.refresh(M, cb)
end

function M.refresh_if_stale()
  return refresh.refresh_if_stale(M)
end

function M.switch(id, line)
  require("awesome.switch").switch(id, line)
end

function M.reload()
  M._hip = nil
  M._registry = nil
end

function M.setup(opts)
  M.config = config.setup(opts)
  return M.config
end

function M.init()
  if M.config == nil then
    M.config = config.setup({})
  end
  local panel = require("awesome.panel")
  command.register("panel", {
    run = function()
      panel.toggle()
    end,
  })
  command.register("search", {
    run = function(args)
      require("awesome.picker").open(args and args:match("^%s*(.*)$") or "")
    end,
  })
  command.register("switch", {
    run = function(args)
      local id = args and args:match("^(%S+)")
      M.switch(id)
    end,
    complete = function(arg_lead)
      local out = {}
      local idx = index.load()
      for _, l in ipairs((idx and idx.lists) or {}) do
        if l.id:sub(1, #arg_lead) == arg_lead then
          table.insert(out, l.id)
        end
      end
      return out
    end,
  })
  command.register("lint", {
    run = function()
      require("awesome.actions").run("lint", panel.current())
    end,
  })
  for _, action in ipairs({ "status", "commit", "push" }) do
    command.register(action, {
      run = function()
        require("awesome.actions").run(action, panel.current())
      end,
    })
  end
  command.register("links", {
    run = function()
      require("awesome.actions").run("links", panel.current())
    end,
  })
  command.register("refresh", {
    run = function()
      M.refresh()
    end,
  })
  command.default = function()
    panel.toggle()
  end
  panel.setup_autocmds()
  command.setup_user_command()
  refresh.start_timer(M)
  vim.schedule(function()
    pcall(refresh.refresh_if_stale, M)
  end)
end

return M
