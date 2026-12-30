---
# vim-awesome-list-mgr-a3hw
title: Fuzzy search picker
status: in-progress
type: epic
created_at: 2026-11-26T23:30:22Z
updated_at: 2026-12-30T18:40:00Z
parent: vim-awesome-list-mgr-1p2v
blocked_by:
    - vim-awesome-list-mgr-3q6f
---

## Goal
Search across all lists, sections and entries (BRIEFING.md section 9).

## Acceptance
- core/fuzzy.lua ranks index items with vim.fn.matchfuzzy; pure and unit-tested
- :Awesome search and / in the panel open a floating prompt plus results window
- results show kind, list, section path and description; matched chars highlighted
- <C-n>/<C-p>/arrows move, <CR> selects, <Esc> closes; works with an empty index
- optional initial query: :Awesome search nixfmt
- responsive with 20k items (results update in under 50 ms per keystroke, measured)

## Tests
Unit tests for ranking; e2e typing a query and selecting a result.
