# Changelog

All notable changes to this project are documented here. The format follows
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

## [Unreleased]

### Added

- Pure Lua plugin skeleton: `require("awesome").setup()`, the `:Awesome`
  command with subcommand dispatch and completion, `:checkhealth awesome`,
  a Neovim 0.10 version guard, README and vimdoc. The old Vimscript
  scaffold is removed.
- Internal: reusable test fixtures (fake HOME, hip config, bare git repos,
  registry repo, child nvim starter, local http server) under
  `tests/helpers/`.
- The plugin reads hip's `config.yaml` itself and resolves each list's
  clone path, clone URL and VCS (git or jj) exactly like hip's
  `internal/clonepath`, including per-provider `clone_pattern_tpl` and
  `vcs_rules`. A minimal YAML reader lives in `lua/awesome/core/yaml.lua`.
- The central registry repo (default `gh:mipmip/awesome-registry`) is
  cloned and pulled at its hip path and its `registry.yaml` validated
  (lists, discovery, exclude). `require("awesome").registry()` returns
  the merged list. Template in `examples/awesome-registry/`.
- Discovery of awesome lists via the GitHub, Codeberg/Forgejo and GitLab
  APIs (topic or name-glob rules from the registry), with pagination and
  token auth through `gh` or the hip provider's `auth.env`.
  `require("awesome").discover()` returns the merged list.
- Async job queue (`lua/awesome/core/jobs.lua`, bounded concurrency) and
  VCS operations (`lua/awesome/core/vcs.lua`): clone (git or colocated jj),
  pull only when clean, status (not_cloned/clean/dirty/ahead), commit and
  push, each sync or async via callback.
- Internal: awesome README parser (`lua/awesome/core/parser.lua`) producing
  sections and entries with 1-based line numbers.
