# Design: async-vcs-jobs

## Files

```
lua/awesome/core/jobs.lua     queue, spawn, wait_all, transport
lua/awesome/core/vcs.lua      detect, clone, pull, status, commit, push (sync + async cb)
lua/awesome/core/registry.lua ensure_cloned delegates to vcs
tests/unit/test_jobs.lua      transport-faked concurrency and callbacks
tests/unit/test_vcs.lua       git and jj against fixture bare remotes (sync forms)
tests/e2e/test_vcs.lua       child nvim: async clone via callback, status, commit, push
```

## Decisions

- Every vcs function has the shape `fn(args, cb)`: with `cb` it enqueues
  `{ cmd, cwd, on_done = cb }` on the job queue; without, it runs
  `vim.system(...):wait()` directly. Both return/produce the same result
  table.
- `vcs.detect(path)`: `.jj` present -> "jj", `.git` present -> "git", else
  nil. Config `vcs` field is only used at clone time.
- jj status: `jj st --no-pager`; output minus the header lines is the
  change list; empty means clean. ahead: `jj log -r 'trunk()..@' --no-graph`
  count; on error, 0.
- jj default branch for push: `git -C <path> symbolic-ref --short refs/remotes/origin/HEAD`
  (colocated repos have a real .git), fallback "main".
- jobs.transport: `{ spawn = function(cmd, opts) -> handle with wait()/kill() }`
  used by test_jobs.lua to simulate concurrency without real processes.
