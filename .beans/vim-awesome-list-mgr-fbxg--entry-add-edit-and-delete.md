---
# vim-awesome-list-mgr-fbxg
title: Entry add, edit and delete
status: completed
openspec-link: openspec/changes/archive/2026-12-30-entry-edit/proposal.md
type: epic
created_at: 2026-11-26T23:30:22Z
updated_at: 2026-11-26T23:30:22Z
parent: vim-awesome-list-mgr-uk4k
---

## Goal
Manage entries from the panel (BRIEFING.md section 10).

## Acceptance
- core/edit.lua: pure text transforms for insert/replace/delete of an entry line, keeping the list's bullet and separator style
- a adds under the section at the cursor via vim.ui.input prompts (name, url, description); inserted in alphabetical position
- e edits the entry at the cursor with prefilled prompts; d deletes after confirmation
- changes go through the README buffer (undo works); the list is re-indexed after write
- invalid URL or empty name is refused with a message

## Tests
Unit tests for transforms; e2e for add, edit, delete via panel keys.
