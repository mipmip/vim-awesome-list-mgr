# Proposal: search-picker

Epic bean: [.beans/vim-awesome-list-mgr-a3hw--fuzzy-search-picker.md](../../../.beans/vim-awesome-list-mgr-a3hw--fuzzy-search-picker.md)
Milestone: 04 Navigation, search and switch (vim-awesome-list-mgr-1p2v)

## What

- `core/fuzzy.lua`: `rank_pos` also returns matched char positions for
  highlighting.
- `lua/awesome/picker.lua`: floating prompt + results window over
  `core/index.flat_items`, ranked with `matchfuzzypos`, matched chars
  highlighted, `<C-n>`/`<C-p>`/arrows move, `<CR>` selects, `<Esc>` closes,
  optional initial query (`:Awesome search nixfmt`), works with an empty
  index.
- `:Awesome search [query]` and `/` in the panel open the picker.

## Why

Search is the fastest way to reach an entry across all lists.

## Out of scope

Selecting a result switches/jumps via the `awesome.switch` API (epic iepd);
until then `<CR>` notifies "not available yet".
