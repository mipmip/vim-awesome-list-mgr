---
# vim-awesome-list-mgr-fdr0
title: Test fixtures and harness
status: completed
type: epic
priority: normal
created_at: 2026-11-26T23:30:22Z
updated_at: 2026-12-30T15:10:00Z
parent: vim-awesome-list-mgr-i56v
openspec-link: openspec/changes/archive/2026-12-30-test-fixtures
blocked_by:
    - vim-awesome-list-mgr-plvv
---

## Goal
Reusable fixtures so every later epic can write unit and e2e tests without network or real HOME (BRIEFING.md section 11).

## Acceptance
- tests/helpers/fixtures.lua builds, in a temp dir: fake HOME, XDG dirs, a hip config.yaml, bare git repos with awesome-style READMEs (several sections, nested headings, TOC, code block), a registry repo with registry.yaml
- helper to start a child nvim with fixture env and setup({ clone_url_template = 'file://...' })
- helper to start and stop a local python3 http.server with chosen status codes
- helper for canned http responses for the core/http layer
- fixtures are cleaned up after each test file
- scripts/test.sh and scripts/coverage-gate.sh work in the dev shell and in nix flake check (adjust them if needed)

## Tests
Self-tests of the helpers (fixture repos clone, http server answers).
