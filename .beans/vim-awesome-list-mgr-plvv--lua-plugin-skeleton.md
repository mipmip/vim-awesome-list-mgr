---
# vim-awesome-list-mgr-plvv
title: Lua plugin skeleton
status: completed
type: epic
priority: normal
created_at: 2026-11-26T23:30:22Z
updated_at: 2026-12-30T14:30:00Z
parent: vim-awesome-list-mgr-i56v
openspec-link: openspec/changes/archive/2026-12-30-lua-plugin-skeleton
---

## Goal
Replace the Vimscript scaffold with the Lua module layout from BRIEFING.md section 3.

## Acceptance
- plugin/awesome-list-mgr.vim, autoload/awesome_list_mgr.vim and the old doc are removed
- plugin/awesome.lua defines `:Awesome` with subcommand dispatch and completion (lua/awesome/command.lua); unknown subcommands give a clear error
- require('awesome').setup(opts) merges and validates options (lua/awesome/config.lua, BRIEFING.md section 4); invalid options report the offending key
- :checkhealth awesome reports nvim version, git, jj, curl and hip config presence
- a guard refuses to load on Neovim < 0.10 with one message
- README.md rewritten for the new plugin (install, setup, commands); doc/awesome.txt vimdoc with tags

## Tests
Unit tests for config merge/validation and command dispatch; e2e test that starts a child nvim, runs setup and :Awesome with no args.
