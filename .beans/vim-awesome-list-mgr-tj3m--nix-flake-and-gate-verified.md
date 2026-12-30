---
# vim-awesome-list-mgr-tj3m
title: Nix flake and gate verified
status: completed
type: epic
priority: normal
created_at: 2026-11-26T23:30:22Z
updated_at: 2026-12-30T15:30:00Z
parent: vim-awesome-list-mgr-i56v
openspec-link: openspec/changes/archive/2026-12-30-nix-gate-verified
blocked_by:
    - vim-awesome-list-mgr-fdr0
---

## Goal
flake.nix (already present, plain nix, no flake-utils) builds and gates the real code on all four systems.

## Acceptance
- `nix flake check` runs package, format and tests checks, including the coverage gate (>= 70% overall, >= 80% lua/awesome/core/)
- `nix develop` gives an isolated nvim (XDG under .dev/) that loads the plugin from $PWD; <Space>rr reloads
- `nix run` opens the dev editor
- `nix build` produces the plugin; buildVimPlugin require check passes
- `nix flake show` lists outputs for x86_64-linux, aarch64-linux, x86_64-darwin, aarch64-darwin
- jj and git are available in the tests sandbox

## Tests
The gate itself; a deliberately failing test must fail `nix flake check` (verify once, do not commit it).
