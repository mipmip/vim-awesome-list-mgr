---
# vim-awesome-list-mgr-3q6f
title: Side panel tree
status: in-progress
type: epic
created_at: 2026-11-26T23:30:22Z
updated_at: 2026-12-30T18:10:00Z
parent: vim-awesome-list-mgr-1p2v
---

## Goal
Full navigation panel: list > section > entry (BRIEFING.md section 9).

## Acceptance
- :Awesome and :Awesome panel toggle a scratch split on the configured side and width
- tree with expand/collapse, nested sections, entry counts, list status markers
- keymaps from the BRIEFING table; actions not yet built show 'not available yet'
- ? shows help; q closes
- re-renders on User AwesomeIndexUpdated, keeping cursor and expanded state
- follows the active list on TabEnter
- highlight groups defined with default links so colorschemes can override

## Tests
e2e with screenshot assertions: open, expand, collapse, refresh re-render, follow tab.
