---
# vim-awesome-list-mgr-350c
title: Move entry and sort section
status: completed
openspec-link: openspec/changes/archive/2026-12-30-entry-order/proposal.md
type: epic
created_at: 2026-11-26T23:30:22Z
updated_at: 2026-11-26T23:30:22Z
parent: vim-awesome-list-mgr-uk4k
blocked_by:
    - vim-awesome-list-mgr-fbxg
---

## Goal
Restructure lists from the panel (BRIEFING.md section 10).

## Acceptance
- m moves the entry at the cursor to a section chosen with vim.ui.select (same list)
- s sorts the section at the cursor alphabetically, case-insensitive, keeping nested bullets with their parent
- both are single undo steps

## Tests
Unit tests for move/sort transforms; e2e for both keys.
