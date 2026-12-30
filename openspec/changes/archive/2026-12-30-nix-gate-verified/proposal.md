# Proposal: nix-gate-verified

Epic bean: [.beans/vim-awesome-list-mgr-tj3m--nix-flake-and-gate-verified.md](../../../.beans/vim-awesome-list-mgr-tj3m--nix-flake-and-gate-verified.md)
Milestone: 01 Foundation (vim-awesome-list-mgr-i56v)

## What

Prove that `flake.nix` and the ship gate work as BRIEFING.md section 12
requires: all four systems evaluate, `nix build` produces a plugin that
passes the buildVimPlugin require check, `nix flake check` runs package,
format and tests checks including the coverage gate, and a deliberately
failing test makes the gate fail.

## Why

Every later epic ships through this gate. If it does not reliably pass or
fail, milestone 07's e2e suite cannot be trusted.

## Out of scope

Changing the flake structure; this change only verifies and records.
