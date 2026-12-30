---
# vim-awesome-list-mgr-tx9d
title: Awesome README parser
status: in-progress
type: epic
priority: normal
created_at: 2026-11-26T23:30:22Z
updated_at: 2026-12-30T14:11:20Z
parent: vim-awesome-list-mgr-45lw
---

## Goal
Turn an awesome README into sections and entries with line numbers (BRIEFING.md section 8).

## Acceptance
- headings level 1-6 with parent links; TOC section skipped
- entry variants: - or * bullets, [Name](url), separators ' - ' and em dash, optional description, nested bullets
- fenced code blocks ignored; HTML comments ignored
- title from first H1, fallback to repo name
- handles a 5000-entry README in under 100 ms (measured in a test)

## Tests
Unit tests with fixture READMEs, including real-world style samples from sindresorhus/awesome conventions.
