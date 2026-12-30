---
# vim-awesome-list-mgr-t7rw
title: Lint into quickfix
status: completed
openspec-link: openspec/changes/archive/2026-12-30-list-lint/proposal.md
type: epic
created_at: 2026-11-26T23:30:22Z
updated_at: 2026-11-26T23:30:22Z
parent: vim-awesome-list-mgr-qo53
---

## Goal
awesome-lint style checks (BRIEFING.md section 10).

## Acceptance
- core/lint.lua rules: entry format, description capital + period, duplicate URLs, alphabetical order, heading level skips, TOC vs headings
- each rule has an id; rules can be disabled via setup({ lint = { disable = { ... } } })
- :Awesome lint and L fill the quickfix list with file, line and rule id

## Tests
Unit tests per rule; e2e: L on a fixture list with known problems.
