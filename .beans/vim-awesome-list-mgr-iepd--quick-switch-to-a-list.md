---
# vim-awesome-list-mgr-iepd
title: Quick switch to a list
status: completed
openspec-link: openspec/changes/archive/2026-12-30-quick-switch/proposal.md
type: epic
created_at: 2026-11-26T23:30:22Z
updated_at: 2026-12-30T19:05:00Z
parent: vim-awesome-list-mgr-1p2v
blocked_by:
    - vim-awesome-list-mgr-3q6f
---

## Goal
Jump to a list, section or entry in its own tab (BRIEFING.md section 9).

## Acceptance
- :Awesome switch <id> with completion of list ids
- reuses a tab whose tcd is the clone, otherwise tabnew + tcd + edit README
- jumps to the section or entry line when selected from panel or search
- clones on demand when the list is not cloned yet, then opens it
- panel and search both use this module

## Tests
e2e: switch from panel, switch from search, reuse of an open tab, on-demand clone.
