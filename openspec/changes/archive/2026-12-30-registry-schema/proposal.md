# Proposal: registry-schema

Epic bean: [.beans/vim-awesome-list-mgr-4jex--registry-repo-and-schema.md](../../../.beans/vim-awesome-list-mgr-4jex--registry-repo-and-schema.md)
Milestone: 02 Registry and hip integration (vim-awesome-list-mgr-syac)

## What

- `core/registry.lua`: validate `registry.yaml` (version, refresh_interval,
  lists, discovery, exclude; unknown keys are errors naming the key path),
  merge explicit lists with discovered ones (explicit wins) minus exclude,
  and ensure the registry repo is cloned/pulled at its hip path using a
  minimal synchronous git (full async VCS is epic vim-awesome-list-mgr-5llk).
- `require("awesome").registry()`: hip-resolve the configured registry
  ref, clone when missing, pull when clean, parse and validate
  `registry.yaml`, return the merged repo list.
- `examples/awesome-registry/`: template registry repo (registry.yaml +
  README) Pim can push as `mipmip/awesome-registry`.

## Why

The registry is the single source of truth for which awesome lists exist;
every later feature reads it.

## Out of scope

Discovery via forge APIs (epic vim-awesome-list-mgr-05c4), the index
(epic vim-awesome-list-mgr-hsx3).
