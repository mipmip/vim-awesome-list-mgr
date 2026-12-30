---
# vim-awesome-list-mgr-h1eq
title: End-to-end journey suite
status: completed
openspec-link: openspec/changes/archive/2026-12-30-journeys/proposal.md
type: epic
created_at: 2026-11-26T23:30:22Z
updated_at: 2026-11-26T23:30:22Z
parent: vim-awesome-list-mgr-0k93
---

## Goal
Prove the PoC works as a whole.

## Acceptance
- tests/e2e/test_journeys.lua covers, each from a fresh fixture HOME: first setup clones registry and lists; panel browse to an entry and jump; search and jump; add entry, lint clean, commit and push; discovery adds a new list after refresh; dirty list is not pulled; periodic refresh triggers when the index is stale
- the suite runs in nix flake check on linux; no network
- flaky waits replaced by explicit polling helpers with timeouts

## Tests
This epic is the tests.
