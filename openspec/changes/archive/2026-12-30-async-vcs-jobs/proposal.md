# Proposal: async-vcs-jobs

Epic bean: [.beans/vim-awesome-list-mgr-5llk--async-vcs-and-job-queue.md](../../../.beans/vim-awesome-list-mgr-5llk--async-vcs-and-job-queue.md)
Milestone: 03 Cloning and index (vim-awesome-list-mgr-45lw)

## What

- `core/jobs.lua`: a job queue over `vim.system` with `max_jobs`
  concurrency, `on_done`/`on_err` callbacks delivered via `vim.schedule`,
  per-job cancel, `jobs.wait_all(timeout)` for tests, and a module-level
  `transport` override so unit tests can fake processes.
- `core/vcs.lua`: clone, pull, status, commit, push for git and colocated
  jj, each with a sync form (used by tests and simple flows) and an async
  form (callback, runs through the queue):
  - clone: `git clone <url> <path>` / `jj git clone --colocate <url> <path>`,
    parent dirs created first
  - status: `not_cloned` / `clean` / `dirty` / `ahead` (git:
    `status --porcelain` + `rev-list --count @{u}..HEAD`; jj: `jj st` +
    `trunk()..@`); an existing clone's VCS is detected from `.jj`
  - pull: only when clean; `git pull --ff-only`; jj: `jj git fetch` then
    `jj rebase -r @ -d trunk()`
  - commit: `git add -A && git commit -m` / `jj commit -m`
  - push: `git push` / `jj bookmark set <default> -r @-` + `jj git push --bookmark <default>`
- Errors carry the command, exit code and stderr.

## Why

Refresh clones and pulls many lists; it must never block the UI.

## Out of scope

The index and refresh pipeline (epic vim-awesome-list-mgr-hsx3) consume
this; registry's synchronous clone is replaced by this module here.
