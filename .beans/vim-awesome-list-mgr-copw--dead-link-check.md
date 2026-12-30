---
# vim-awesome-list-mgr-copw
title: Dead link check
status: completed
openspec-link: openspec/changes/archive/2026-12-30-dead-links/proposal.md
type: epic
created_at: 2026-11-26T23:30:22Z
updated_at: 2026-11-26T23:30:22Z
parent: vim-awesome-list-mgr-qo53
---

## Goal
Asynchronously find broken links (BRIEFING.md section 10).

## Acceptance
- core/links.lua: curl -sIL with timeout, GET fallback on 405, concurrency limit, dedup of URLs
- :Awesome links and K check the current list with progress; results into quickfix
- results cached per URL for the session

## Tests
Unit tests with fake http; e2e against the local http.server fixture (200, 404, 405, timeout).
