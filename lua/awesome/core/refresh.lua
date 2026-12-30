local index = require("awesome.core.index")
local jobs = require("awesome.core.jobs")
local util = require("awesome.util")

local M = {}

local refreshing = false

function M.refresh(awesome, cb)
  if refreshing then
    if cb then
      cb(nil, { skipped = true })
    end
    return
  end

  util.notify("refreshing index...")
  local reg = awesome.registry()
  local disc = awesome.discover()
  refreshing = true
  local lists = disc.lists
  local cfg = awesome.config
  local hip_cfg = awesome.hip()
  local resolved = {}
  local names, readmes = {}, {}
  for _, entry in ipairs(lists) do
    local ok, r = pcall(awesome.resolve, entry.repo)
    if ok then
      table.insert(resolved, r)
      names[entry.repo] = entry.name
      readmes[entry.repo] = entry.readme
    else
      util.notify("skipping " .. entry.repo .. ": " .. tostring(r), vim.log.levels.WARN)
    end
  end
  local pending = 0
  local had_error = false
  local function finish_one()
    pending = pending - 1
    if pending > 0 then
      return
    end
    local idx = index.load() or { lists = {} }
    for _, r in ipairs(resolved) do
      index.reindex_list(idx, r, names[r.id], readmes[r.id])
    end
    index.save(idx)
    refreshing = false
    vim.schedule(function()
      vim.api.nvim_exec_autocmds("User", { pattern = "AwesomeIndexUpdated" })
      util.notify("index updated: " .. #idx.lists .. " lists")
      if cb then
        cb(had_error and "partial" or nil, idx)
      end
    end)
  end
  for _, r in ipairs(resolved) do
    local vcs = require("awesome.core.vcs")
    if not vcs.is_cloned(r.path) then
      if cfg.auto_clone then
        pending = pending + 1
        vcs.clone(r, function(err)
          if err then
            had_error = true
            util.notify("clone failed for " .. r.id, vim.log.levels.WARN)
          end
          finish_one()
        end)
      end
    else
      pending = pending + 1
      vcs.pull(r, function(err)
        if err then
          had_error = true
          util.notify("pull failed for " .. r.id, vim.log.levels.WARN)
        end
        finish_one()
      end)
    end
  end
  if pending == 0 then
    finish_one()
  end
end

function M.refresh_if_stale(awesome)
  local interval = awesome.config.refresh_interval_seconds
  local reg = awesome.registry()
  if reg.refresh_interval and awesome.config.refresh_interval == "24h" then
    local parsed = require("awesome.core.config").parse_duration(reg.refresh_interval)
    if parsed then
      interval = parsed
    end
  end
  local idx = index.load()
  local stale = true
  if idx and idx.generated_at then
    local y, mo, d, h, mi, s = idx.generated_at:match("(%d+)-(%d+)-(%d+)T(%d+):(%d+):(%d+)Z")
    if y then
      local t = os.time({ year = y, month = mo, day = d, hour = h, min = mi, sec = s })
      stale = os.time() - t > interval
    end
  end
  if stale then
    M.refresh(awesome)
  end
  return stale
end

function M.start_timer(awesome)
  if M._timer then
    return M._timer
  end
  local timer = vim.loop.new_timer()
  M._timer = timer
  timer:start(
    3600 * 1000,
    3600 * 1000,
    vim.schedule_wrap(function()
      pcall(M.refresh_if_stale, awesome)
    end)
  )
  return timer
end

return M
