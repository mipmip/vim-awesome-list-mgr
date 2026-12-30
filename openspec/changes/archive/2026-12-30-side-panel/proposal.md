# Proposal: side-panel

Epic bean: [.beans/vim-awesome-list-mgr-3q6f--side-panel-tree.md](../../../.beans/vim-awesome-list-mgr-3q6f--side-panel-tree.md)
Milestone: 04 Navigation, search and switch (vim-awesome-list-mgr-1p2v)

## What

- `core/tree.lua` (pure): turn the index into flat tree lines (list > section
  > entry) given an expanded-state map and a status function.
- `lua/awesome/panel.lua` (UI): scratch vertical split on the configured
  side/width, tree rendering with highlight groups, buffer-local keymaps from
  BRIEFING.md section 9 (actions of later milestones answer "not available
  yet"), `?` help float, `q` close, re-render on `User AwesomeIndexUpdated`
  keeping cursor and expanded state, follow the active list on `TabEnter`.
- `:Awesome` with no subcommand toggles the panel, same as `:Awesome panel`.

## Why

The panel is the main navigation surface; search and switch (next epics)
attach to it.

## Out of scope

Search picker (a3hw), quick switch (iepd), editing/lint/links/repo ops
(milestones 05/06): their keys exist but report "not available yet".
