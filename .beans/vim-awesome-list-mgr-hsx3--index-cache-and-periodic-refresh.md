---
# vim-awesome-list-mgr-hsx3
title: Index cache and periodic refresh
status: completed
type: epic
priority: normal
created_at: 2026-11-26T23:30:22Z
updated_at: 2026-12-30T18:00:00Z
parent: vim-awesome-list-mgr-45lw
openspec-link: openspec/changes/archive/2026-12-30-index-refresh
blocked_by:
    - vim-awesome-list-mgr-5llk
    - vim-awesome-list-mgr-tx9d
---

## Goal
Build, store and refresh the index that powers panel and search (BRIEFING.md section 7).

## Acceptance
- core/index.lua builds the schema in BRIEFING.md section 7, writes atomically to stdpath('cache')/awesome/index.json, loads it on setup
- refresh pipeline: registry pull, discovery, clone missing (auto_clone), pull clean clones, parse, write; fully async
- timer: on setup and hourly, refresh when older than refresh_interval
- :Awesome refresh forces a refresh with progress notifications
- User AwesomeIndexUpdated autocmd fires after each write
- a corrupt or old-version index is rebuilt, not fatal
- single-list re-index API for use after edits

## Tests
Unit tests for build/load/save/version; e2e: fresh setup against fixtures clones all lists and produces the expected index.
