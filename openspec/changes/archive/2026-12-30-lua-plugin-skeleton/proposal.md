# Proposal: lua-plugin-skeleton

Epic bean: [.beans/vim-awesome-list-mgr-plvv--lua-plugin-skeleton.md](../../../.beans/vim-awesome-list-mgr-plvv--lua-plugin-skeleton.md)
Milestone: 01 Foundation (vim-awesome-list-mgr-i56v)

## What

Replace the Vimscript hello-world scaffold with the Lua plugin skeleton
for awesome.nvim: module layout from BRIEFING.md section 3, a working
`require("awesome").setup()`, the `:Awesome` command with subcommand
dispatch and completion, `:checkhealth awesome`, a Neovim version
guard, rewritten README and vimdoc, plus the first unit and e2e tests.

## Why

The plugin is Neovim-only, pure Lua, with no runtime dependencies
(BRIEFING.md section 2). The Vimscript files break the nix
`buildVimPlugin` require check and would be dead code the moment the Lua
modules exist. Everything later (registry, index, panel) builds on
`config` and `command`, so they need a tested base now.

## Out of scope

Registry, hip integration, index, panel, search, editing, lint, links,
repo ops (milestones 02-06). No behaviour beyond setup, command
dispatch and health.
