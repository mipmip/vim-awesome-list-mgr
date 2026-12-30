local http = require("awesome.core.http")
local fixtures = require("helpers.fixtures")

local T = MiniTest.new_set()

T["real requests against local server"] = function()
  local srv = fixtures.start_http_server()
  local ok = http.request("GET", srv.url .. "/ok")
  MiniTest.expect.equality(ok.status, 200)
  MiniTest.expect.equality(ok.body, "ok")
  local missing = http.request("GET", srv.url .. "/missing")
  MiniTest.expect.equality(missing.status, 404)
  local head = http.request("HEAD", srv.url .. "/ok")
  MiniTest.expect.equality(head.status, 200)
  MiniTest.expect.equality(head.body, "\n")
  srv.stop()
end

T["timeout on slow route"] = function()
  local srv = fixtures.start_http_server()
  local start = vim.loop.now()
  local ok, err = pcall(http.request, "GET", srv.url .. "/slow", { timeout = 1 })
  local elapsed = (vim.loop.now() - start) / 1000
  MiniTest.expect.equality(ok, false)
  MiniTest.expect.equality(elapsed < 5, true)
  srv.stop()
end

T["canned transport overrides curl"] = function()
  http.transport =
    fixtures.canned({ ["GET https://x.example"] = { status = 200, body = "y", headers = {} } })
  local res = http.request("GET", "https://x.example")
  MiniTest.expect.equality(res.status, 200)
  MiniTest.expect.equality(res.body, "y")
  http.transport = nil
end

T["get_json decodes and checks status"] = function()
  local srv = fixtures.start_http_server()
  http.transport = fixtures.canned({
    ["GET " .. srv.url .. "/ok"] = {
      status = 200,
      body = vim.fn.json_encode({ hello = "world" }),
      headers = {},
    },
  })
  local data = http.get_json(srv.url .. "/ok")
  MiniTest.expect.equality(data.hello, "world")
  http.transport = fixtures.canned({
    ["GET " .. srv.url .. "/missing"] = { status = 404, body = "nope", headers = {} },
  })
  local ok, err = pcall(http.get_json, srv.url .. "/missing")
  MiniTest.expect.equality(ok, false)
  MiniTest.expect.equality(err:match("404") ~= nil, true)
  http.transport = nil
  srv.stop()
end

return T
