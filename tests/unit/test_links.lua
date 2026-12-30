local T = MiniTest.new_set()
T["deduplicates and caches probes with bounded concurrency"] = function()
  local links = require("awesome.core.links")
  local calls = 0
  local pending = {}
  local opts = {
    concurrency = 1,
    probe = function(method, url, timeout, cb)
      calls = calls + 1
      table.insert(pending, cb)
    end,
  }
  local entries = { { url = "https://a" }, { url = "https://a" }, { url = "https://b" } }
  local results
  local function run()
    links.check(entries, opts, function() end, function(errors)
      results = errors
    end)
  end
  run()
  MiniTest.expect.equality(calls, 1)
  pending[1](405)
  pending[2](200)
  vim.wait(500, function()
    return calls == 3
  end)
  pending[3](404)
  vim.wait(500, function()
    return results ~= nil
  end)
  MiniTest.expect.equality(#results, 1)
  run()
  MiniTest.expect.equality(calls, 3)
end
return T
