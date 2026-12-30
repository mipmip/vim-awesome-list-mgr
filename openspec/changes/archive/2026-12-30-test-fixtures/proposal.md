# Proposal: test-fixtures

Epic bean: [.beans/vim-awesome-list-mgr-fdr0--test-fixtures-and-harness.md](../../../.beans/vim-awesome-list-mgr-fdr0--test-fixtures-and-harness.md)
Milestone: 01 Foundation (vim-awesome-list-mgr-i56v)

## What

Create `tests/helpers/fixtures.lua` (plus a small python http server) so
every later epic can write unit and e2e tests without touching the network
or the real `$HOME` (BRIEFING.md section 11): a fake HOME with XDG dirs,
a hip `config.yaml`, bare git repos containing awesome-style READMEs, a
registry repo with `registry.yaml`, a child-nvim starter wired to the
fixtures, a local http server for link-check tests, and a canned-response
helper for the future `core/http.lua`.

## Why

Every epic from milestone 02 on needs the same sandbox. Building it once
keeps tests hermetic; `nix flake check` runs in a sandbox without
network, so fixtures must be local.

## Out of scope

The yaml reader, hip config parsing and clone-url derivation (epic
vim-awesome-list-mgr-w1at) are only consumed here, not implemented. The
canned http helper defines the shape `core/http.lua` will use.
