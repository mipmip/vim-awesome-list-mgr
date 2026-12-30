local http = require("awesome.core.http")
local M = { cache = {} }

function M.check(entries, opts, progress, done)
  local queue, seen = {}, {}
  for _, e in ipairs(entries) do
    if e.url:match("^https?://") and not seen[e.url] then
      seen[e.url] = true
      table.insert(queue, e)
    end
  end
  local errors = {}
  local next_index, active, count = 1, 0, 0
  local pump
  local function finish(e, status)
    M.cache[e.url] = status
    count = count + 1
    if status < 200 or status >= 400 then
      table.insert(errors, { line = e.line, url = e.url, status = status })
    end
    progress(count, #queue)
  end
  local function start(e)
    active = active + 1
    local probe = opts.probe or http.probe
    local function complete(status)
      active = active - 1
      finish(e, status)
      vim.schedule(pump)
    end
    probe("HEAD", e.url, opts.timeout, function(status)
      if status == 405 then
        probe("GET", e.url, opts.timeout, complete)
      else
        complete(status)
      end
    end)
  end
  local reported = false
  pump = function()
    while active < opts.concurrency and next_index <= #queue do
      local e = queue[next_index]
      next_index = next_index + 1
      if M.cache[e.url] then
        finish(e, M.cache[e.url])
      else
        start(e)
      end
    end
    if not reported and count == #queue then
      reported = true
      table.sort(errors, function(a, b)
        return a.line < b.line
      end)
      done(errors)
    end
  end
  pump()
end
return M
