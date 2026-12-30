---
# vim-awesome-list-mgr-5llk
title: Async VCS and job queue
status: completed
type: epic
priority: normal
created_at: 2026-11-26T23:30:22Z
updated_at: 2026-12-30T17:40:00Z
parent: vim-awesome-list-mgr-45lw
openspec-link: openspec/changes/archive/2026-12-30-async-vcs-jobs
---

## Goal
Non-blocking clone, pull, status, commit and push for git and colocated jj (BRIEFING.md sections 5 and 10).

## Acceptance
- core/jobs.lua runs vim.system jobs with max_jobs concurrency, callbacks on the main loop, cancellation
- core/vcs.lua: clone (git clone / jj git clone --colocate) creating parent dirs; pull (git pull --ff-only / jj git fetch + rebase onto trunk only when clean); status (clean, dirty, ahead, not cloned); commit; push
- VCS of an existing clone is detected from .jj presence, not only from config
- a dirty working copy is never pulled
- errors carry the command and stderr

## Tests
Unit and integration tests against fixture bare repos for both git and jj.
