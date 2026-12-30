# Proposal: index-refresh

Epic bean: [.beans/vim-awesome-list-mgr-hsx3--index-cache-and-periodic-refresh.md](../../../.beans/vim-awesome-list-mgr-hsx3--index-cache-and-periodic-refresh.md)
Milestone: 03 Cloning and index (vim-awesome-list-mgr-45lw)

## What

- `core/index.lua`: build/load/save the index at
  `stdpath("cache")/awesome/index.json` (atomic temp+rename), schema from
  BRIEFING.md section 7, version-checked; corrupt or old index rebuilds.
- `core/fuzzy.lua`: rank flat index items with `vim.fn.matchfuzzypos`.
- `core/refresh.lua`: the refresh pipeline, fully async through the job
  queue: pull registry, run discovery, clone missing lists (when
  `auto_clone`), pull clean clones, parse each README, write the index, then
  fire `User AwesomeIndexUpdated`. Progress via `vim.notify`.
- `require("awesome").refresh(cb?)` and `:Awesome refresh`; on setup a
  `vim.uv` timer checks hourly whether the index is older than
  `refresh_interval` and refreshes when stale.
- `require("awesome").index()` returns the loaded index.

## Why

Panel and search read only this cache, so refresh must be safe to run in
the background.

## Out of scope

Panel/search UI (milestone 04).
