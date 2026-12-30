local jobs = require("awesome.core.jobs")

local T = MiniTest.new_set()

local function fake_transport(durations)
  local events = {}
  local active = 0
  local max_active = 0
  return {
    events = events,
    max_active = function()
      return max_active
    end,
    start = function(job, on_exit)
      active = active + 1
      max_active = math.max(max_active, active)
      local started = vim.loop.now()
      table.insert(events, { cmd = job.cmd, start = started })
      vim.defer_fn(function()
        active = active - 1
        table.insert(events, { cmd = job.cmd, finish = vim.loop.now() })
        on_exit({ code = 0, stdout = "", stderr = "" })
      end, durations[job.cmd[1]] or 50)
    end,
  }
end

T["concurrency is bounded by max_jobs"] = function()
  jobs.max_jobs = 2
  local transport = fake_transport({ sleep = 80 })
  jobs.transport = transport
  for _ = 1, 5 do
    jobs.run({ "sleep", "x" })
  end
  MiniTest.expect.equality(jobs.wait_all(5000), true)
  jobs.transport = nil
  jobs.max_jobs = 4
  MiniTest.expect.equality(transport.max_active() <= 2, true)
  MiniTest.expect.equality(#transport.events, 10)
end

T["callbacks run on the main loop"] = function()
  jobs.max_jobs = 4
  local in_main = nil
  jobs.transport = fake_transport({ quick = 10 })
  jobs.run({ "quick" }, {
    on_done = function()
      in_main = not vim.in_fast_event()
    end,
  })
  jobs.wait_all(5000)
  jobs.transport = nil
  MiniTest.expect.equality(in_main, true)
end

T["failing job calls on_err"] = function()
  jobs.transport = {
    start = function(job, on_exit)
      vim.defer_fn(function()
        on_exit({ code = 1, stdout = "", stderr = "boom" })
      end, 10)
    end,
  }
  local got_err = nil
  jobs.run({ "fail" }, {
    on_err = function(res)
      got_err = res.stderr
    end,
  })
  jobs.wait_all(5000)
  jobs.transport = nil
  MiniTest.expect.equality(got_err, "boom")
end

T["wait_all times out when a job hangs"] = function()
  jobs.transport = {
    start = function(_, _) end,
  }
  jobs.run({ "hang" })
  local ok = jobs.wait_all(200)
  jobs.transport = nil
  jobs.cancel_all()
  MiniTest.expect.equality(ok, false)
end

return T
