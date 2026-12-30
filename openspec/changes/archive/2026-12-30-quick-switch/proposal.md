# Proposal: quick-switch

Epic bean: [.beans/vim-awesome-list-mgr-iepd--quick-switch-to-a-list.md](../../../.beans/vim-awesome-list-mgr-iepd--quick-switch-to-a-list.md)
Milestone: 04 Navigation, search and switch (vim-awesome-list-mgr-1p2v)

## What

- `lua/awesome/switch.lua`: `switch(id, line?)` reuses a tab whose `tcd` is
  the clone, otherwise `:tabnew` + `:tcd` + edit README; jumps to `line`;
  clones on demand when not cloned yet.
- `require("awesome").switch(id, line?)` API; `:Awesome switch <id>` with
  completion of list ids from the index.
- Panel `<CR>` and picker `<CR>` call this module.

## Why

One canonical way to open a list; panel and search both delegate to it.

## Out of scope

Editing inside the list (milestone 05).
