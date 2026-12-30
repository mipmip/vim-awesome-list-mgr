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
