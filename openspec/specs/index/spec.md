# index Specification

## Purpose

TBD - created by archiving change index-refresh. Update Purpose after archive.

## Requirements

### Requirement: index storage

`core/index.lua` SHALL store the index as JSON at
`stdpath("cache")/awesome/index.json` with `version: 1`,
`generated_at`, and `lists` (id, title, path, readme, vcs, cloned,
sections with title/level/line/parent/entries). Writes SHALL be atomic
(temp file + rename). `load()` SHALL return nil for a missing, corrupt or
wrong-version file.

#### Scenario: roundtrip

- GIVEN a built index
- WHEN saved and loaded again
- THEN the lists are equal

#### Scenario: corrupt file

- GIVEN a cache file containing "not json"
- WHEN load runs
- THEN it returns nil without error

### Requirement: refresh pipeline

`require("awesome").refresh(cb?)` SHALL: pull the registry, run
discovery, resolve every list via hip, clone missing lists when
`auto_clone` is true, pull clean clones, parse each cloned list's README,
write the index and fire `User AwesomeIndexUpdated`. It SHALL NOT block the
UI: all VCS work goes through the job queue and `cb` (when given) runs on
the main loop after the index is written.

#### Scenario: e2e fresh setup

- GIVEN a child nvim with fixture env, a registry remote and two list
  remotes
- WHEN `require("awesome").refresh()` runs and the job queue drains
- THEN both lists are cloned under the fixture home, the index file exists
  under the child's cache dir, contains both lists with sections and
  entries, and the `AwesomeIndexUpdated` autocmd fired

#### Scenario: dirty list is not pulled but still indexed

- GIVEN a cloned list with an uncommitted change
- WHEN refresh runs
- THEN the list is still in the index and no error occurs

#### Scenario: auto_clone off

- GIVEN `auto_clone = false` and an uncloned list
- WHEN refresh runs
- THEN the index lists it with `cloned = false` and no sections

### Requirement: periodic refresh

On setup the plugin SHALL check whether the index is missing or older than
`refresh_interval` and refresh when stale, then re-check hourly via a
`vim.uv` timer. `refresh_interval` from the registry SHALL be honored when
the setup option is left at its default.

#### Scenario: stale index triggers refresh

- GIVEN a child with a pre-written index whose generated_at is 2 days old
  and refresh_interval "24h"
- WHEN `require("awesome").refresh_if_stale()` runs
- THEN a refresh happens (index rewritten, generated_at updated)

#### Scenario: fresh index does not refresh

- GIVEN a fresh index
- WHEN `refresh_if_stale()` runs
- THEN no refresh happens

### Requirement: fuzzy query

`core/fuzzy.lua` `rank(query, items, text_fn, limit)` SHALL return the
top `limit` items ordered by `vim.fn.matchfuzzypos` score, case-insensitive,
with items whose text does not match excluded.

#### Scenario: ranking

- GIVEN items with texts "nixfmt", "nix search", "vim"
- WHEN ranked with query "nix"
- THEN "nixfmt" and "nix search" come before "vim" is excluded, and
  "nixfmt" ranks first

### Requirement: :Awesome refresh

`:Awesome refresh` SHALL run the refresh pipeline with progress
notifications and report the number of indexed lists when done.

#### Scenario: command

- GIVEN a child with fixtures
- WHEN `:Awesome refresh` runs and the queue drains
- THEN the notification mentions the list count and the index is written
