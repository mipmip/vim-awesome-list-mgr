local jobs = require("awesome.core.jobs")
local util = require("awesome.util")

local M = {}

local function base_env()
  local env = {}
  if not os.getenv("JJ_USER") then
    env.JJ_USER = "awesome"
  end
  if not os.getenv("JJ_EMAIL") then
    env.JJ_EMAIL = "awesome@localhost"
  end
  return env
end

local function run_sync(cmd, cwd)
  return vim.system(cmd, { cwd = cwd, text = true, env = base_env() }):wait()
end

local function run_seq(cmds, cwd, cb)
  local i = 0
  local function next_cmd()
    i = i + 1
    if i > #cmds then
      if cb then
        cb(nil, { code = 0 })
      end
      return { code = 0 }
    end
    local cmd = cmds[i]
    if cb then
      jobs.run(cmd, {
        cwd = cwd,
        on_done = function()
          next_cmd()
        end,
        on_err = function(res)
          cb(res, nil)
        end,
      })
      return nil
    end
    local res = run_sync(cmd, cwd)
    if res.code ~= 0 then
      return res
    end
    return next_cmd()
  end
  return next_cmd()
end

local function fail(res, what)
  util.error(what .. " failed (exit " .. res.code .. "): " .. vim.trim(res.stderr or ""))
end

function M.detect(path)
  if vim.fn.isdirectory(path .. "/.jj") == 1 then
    return "jj"
  end
  if vim.fn.isdirectory(path .. "/.git") == 1 then
    return "git"
  end
  return nil
end

function M.is_cloned(path)
  return M.detect(path) ~= nil
end

function M.status(path)
  local vcs = M.detect(path)
  if not vcs then
    return "not_cloned"
  end
  if vcs == "jj" then
    local st = run_sync({ "jj", "st", "--no-pager" }, path)
    local dirty = false
    for line in (st.stdout or ""):gmatch("[^\n]+") do
      if line:match("^%s*[AMDR] ") then
        dirty = true
      end
    end
    if dirty then
      return "dirty"
    end
    local ahead_res = run_sync(
      { "jj", "log", "-r", "(trunk()..@) ~ empty()", "--no-graph", "-T", "commit_id" },
      path
    )
    local ahead = 0
    if ahead_res.code == 0 then
      for _ in (ahead_res.stdout or ""):gmatch("%S+") do
        ahead = ahead + 1
      end
    end
    if ahead > 0 then
      return "ahead"
    end
    return "clean"
  end
  local st = run_sync({ "git", "status", "--porcelain" }, path)
  if vim.trim(st.stdout or "") ~= "" then
    return "dirty"
  end
  local ahead_res = run_sync({ "git", "rev-list", "--count", "@{u}..HEAD" }, path)
  local ahead = tonumber(vim.trim(ahead_res.stdout or "0")) or 0
  if ahead > 0 then
    return "ahead"
  end
  return "clean"
end

function M.clone(resolved, cb)
  if M.is_cloned(resolved.path) then
    local res = { code = 0, skipped = true }
    if cb then
      cb(nil, res)
    end
    return res
  end
  vim.fn.mkdir(vim.fn.fnamemodify(resolved.path, ":h"), "p")
  local cmd
  if resolved.vcs == "jj" then
    cmd = { "jj", "git", "clone", "--colocate", resolved.url, resolved.path }
  else
    cmd = { "git", "clone", resolved.url, resolved.path }
  end
  local res = run_seq({ cmd }, nil, cb)
  if cb or res.code == 0 then
    return res
  end
  fail(res, "clone " .. resolved.id)
end

function M.pull(resolved, cb)
  local path = resolved.path
  if not M.is_cloned(path) then
    return M.clone(resolved, cb)
  end
  if M.status(path) == "dirty" then
    if cb then
      cb(nil, { code = 0, skipped = true })
      return { code = 0, skipped = true }
    end
    return { code = 0, skipped = true }
  end
  local vcs = M.detect(path)
  local cmds
  if vcs == "jj" then
    cmds = {
      { "jj", "git", "fetch" },
      { "jj", "rebase", "-r", "@", "-d", "trunk()" },
    }
  else
    cmds = { { "git", "pull", "--ff-only" } }
  end
  local res = run_seq(cmds, path, cb)
  if cb or res.code == 0 then
    return res
  end
  fail(res, "pull " .. resolved.id)
end

function M.commit(path, msg, cb)
  local vcs = M.detect(path)
  local cmd
  if vcs == "jj" then
    cmd = { "jj", "commit", "-m", msg }
  else
    cmd = { "sh", "-c", "git add -A && git commit -m " .. vim.fn.shellescape(msg) }
  end
  local res = run_seq({ cmd }, path, cb)
  if cb or res.code == 0 then
    return res
  end
  fail(res, "commit " .. path)
end

function M.default_branch(path)
  local res = run_sync({ "git", "symbolic-ref", "--short", "refs/remotes/origin/HEAD" }, path)
  if res.code == 0 and vim.trim(res.stdout or "") ~= "" then
    return vim.trim(res.stdout)
  end
  return "main"
end

function M.push(path, cb)
  local vcs = M.detect(path)
  local cmds
  if vcs == "jj" then
    local branch = M.default_branch(path)
    cmds = {
      { "jj", "bookmark", "set", branch, "-r", "@-" },
      { "jj", "git", "push", "--bookmark", branch },
    }
  else
    cmds = { { "git", "push" } }
  end
  local res = run_seq(cmds, path, cb)
  if cb or res.code == 0 then
    return res
  end
  fail(res, "push " .. path)
end

return M
