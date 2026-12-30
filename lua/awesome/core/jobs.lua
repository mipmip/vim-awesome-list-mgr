local M = {
  transport = nil,
  max_jobs = 4,
}

local queue = {}
local running = {}
local running_count = 0
local next_id = 1

local function default_start(job, on_exit)
  job.handle = vim.system(job.cmd, { cwd = job.cwd, text = true, env = job.env }, function(res)
    vim.schedule(function()
      on_exit(res)
    end)
  end)
end

local function pump()
  while running_count < M.max_jobs and #queue > 0 do
    local job = table.remove(queue, 1)
    if job.cancelled then
      goto continue
    end
    running[job.id] = job
    running_count = running_count + 1
    local id = job.id
    local starter = M.transport or { start = default_start }
    starter.start(job, function(res)
      running[id] = nil
      running_count = running_count - 1
      if not job.cancelled then
        if res.code == 0 then
          if job.on_done then
            job.on_done(res)
          end
        elseif job.on_err then
          job.on_err(res)
        end
      end
      pump()
    end)
    ::continue::
  end
end

function M.run(cmd, opts)
  opts = opts or {}
  local job = {
    id = next_id,
    cmd = cmd,
    env = opts.env,
    cwd = opts.cwd,
    on_done = opts.on_done,
    on_err = opts.on_err,
    cancelled = false,
  }
  next_id = next_id + 1
  table.insert(queue, job)
  pump()
  return job
end

function M.cancel(job)
  job.cancelled = true
  if job.handle and job.handle.kill then
    job.handle:kill("sigterm")
  end
end

function M.cancel_all()
  for _, job in ipairs(queue) do
    M.cancel(job)
  end
  for id, job in pairs(running) do
    M.cancel(job)
    running[id] = nil
  end
  running_count = 0
  queue = {}
end

function M.active_count()
  return #queue + running_count
end

function M.wait_all(timeout_ms)
  local deadline = vim.loop.now() + (timeout_ms or 30000)
  while M.active_count() > 0 and vim.loop.now() < deadline do
    vim.wait(20)
  end
  return M.active_count() == 0
end

return M
