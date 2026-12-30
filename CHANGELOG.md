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
