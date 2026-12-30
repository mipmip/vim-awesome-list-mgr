local util = require("awesome.util")

local M = {
  transport = nil,
}

local function parse_headers(raw)
  local headers = {}
  for line in raw:gmatch("[^\r\n]+") do
    local k, v = line:match("^([%w-]+):%s*(.-)$")
    if k then
      headers[k:lower()] = v
    end
  end
  return headers
end

function M.request(method, url, opts)
  opts = opts or {}
  if M.transport then
    return M.transport.request(method, url, opts)
  end
  local args = {
    "curl",
    "-sS",
    "-D",
    "-",
    "-o",
    "-",
    "--max-time",
    tostring(opts.timeout or 30),
  }
  if method == "HEAD" then
    table.insert(args, "-I")
  else
    table.insert(args, "-X")
    table.insert(args, method)
  end
  for k, v in pairs(opts.headers or {}) do
    table.insert(args, "-H")
    table.insert(args, k .. ": " .. v)
  end
  if opts.body then
    table.insert(args, "--data-binary")
    table.insert(args, opts.body)
  end
  table.insert(args, url)
  local res = vim.system(args, { text = true }):wait()
  if res.code ~= 0 then
    util.error("http " .. method .. " " .. url .. " failed: " .. vim.trim(res.stderr or ""))
  end
  local out = res.stdout or ""
  local sep = out:find("\r\n\r\n")
  local head, body
  if sep then
    head = out:sub(1, sep - 1)
    body = out:sub(sep + 4)
  else
    sep = out:find("\n\n")
    if sep then
      head = out:sub(1, sep - 1)
      body = out:sub(sep + 2)
    else
      head = ""
      body = out
    end
  end
  local status = tonumber(head:match("HTTP/%S+%s+(%d+)")) or 0
  return { status = status, headers = parse_headers(head), body = body }
end

function M.get_json(url, opts)
  opts = opts or {}
  local headers = vim.tbl_extend("force", opts.headers or {}, { Accept = "application/json" })
  local res = M.request("GET", url, vim.tbl_extend("force", opts, { headers = headers }))
  if res.status < 200 or res.status >= 300 then
    util.error("GET " .. url .. " returned " .. res.status .. ": " .. res.body:sub(1, 200))
  end
  local ok, decoded = pcall(vim.fn.json_decode, res.body)
  if not ok then
    util.error("GET " .. url .. ": invalid JSON")
  end
  return decoded, res.headers
end

function M.probe(method, url, timeout, done)
  local cmd = {
    "curl",
    "-q",
    "-sSL",
    "--globoff",
    "--proto",
    "=http,https",
    "--max-time",
    tostring(timeout),
    "-o",
    "/dev/null",
    "-w",
    "%{http_code}",
  }
  if method == "HEAD" then
    table.insert(cmd, "-I")
  end
  vim.list_extend(cmd, { "--", url })
  vim.system(
    cmd,
    { text = true },
    vim.schedule_wrap(function(res)
      done(res.code == 0 and tonumber(res.stdout) or 0)
    end)
  )
end
return M
