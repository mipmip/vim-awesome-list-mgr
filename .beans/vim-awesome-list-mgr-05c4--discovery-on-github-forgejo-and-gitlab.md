---
# vim-awesome-list-mgr-05c4
title: Discovery on GitHub, Forgejo and GitLab
status: completed
type: epic
priority: normal
created_at: 2026-11-26T23:30:22Z
updated_at: 2026-12-30T17:05:00Z
parent: vim-awesome-list-mgr-syac
openspec-link: openspec/changes/archive/2026-12-30-forge-discovery
blocked_by:
    - vim-awesome-list-mgr-4jex
---

## Goal
Find awesome lists by topic or name glob per owner on every hip provider type (BRIEFING.md section 6).

## Acceptance
- core/http.lua wraps curl via vim.system with headers, timeout and pagination support; tests replace it
- github: users and orgs repo listing with topics; token from `gh auth token`, then the env var in hip auth.env
- codeberg (Forgejo API v1) and gitlab (API v4, groups and users, topics) with token from auth.env
- pagination is followed; rate-limit and auth errors are reported once, not per page
- results are cached with the index; on failure the last known result is kept with a warning
- forks and archived repos follow the provider's include_forks / include_archived settings

## Tests
Unit tests per provider with canned JSON pages, including pagination and error cases.
