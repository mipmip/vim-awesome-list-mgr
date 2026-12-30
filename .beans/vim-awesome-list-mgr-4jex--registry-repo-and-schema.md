---
# vim-awesome-list-mgr-4jex
title: Registry repo and schema
status: completed
type: epic
priority: normal
created_at: 2026-11-26T23:30:22Z
updated_at: 2026-12-30T16:40:00Z
parent: vim-awesome-list-mgr-syac
openspec-link: openspec/changes/archive/2026-12-30-registry-schema
blocked_by:
    - vim-awesome-list-mgr-w1at
---

## Goal
Load the central registry (gh:mipmip/awesome-registry, registry.yaml) as described in BRIEFING.md section 6.

## Acceptance
- core/registry.lua validates version, refresh_interval, lists, discovery, exclude; unknown keys are errors with a path to the key
- the registry repo is cloned to its hip path when missing and pulled on refresh (through core/vcs.lua once it exists; a minimal git clone is fine in this epic)
- explicit lists, merged with discovered ones, minus exclude, explicit wins on duplicates
- refresh_interval parses 30m, 6h, 1d style durations; setup option overrides
- examples/awesome-registry/ holds a template registry repo (registry.yaml + README) Pim can push as mipmip/awesome-registry

## Tests
Unit tests for schema and merge rules; e2e: setup against the fixture registry repo clones it to the hip path.
