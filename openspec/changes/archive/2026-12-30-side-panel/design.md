# Design: side-panel

## Tree model

`core/tree.lua` builds a flat list of nodes from the index:

- node = `{ id, kind ("list"|"section"|"entry"), depth, label, list_id, path, line, children }`
- ids: `L:<list-id>`, `S:<list-id>:<section path>`, `E:<list-id>:<section path>:<line>`
- lists default to expanded, sections to collapsed; the panel keeps the
  expanded map across re-renders.

## Panel window

- vertical split, `panel.side` ("left"/"right"), `panel.width`, scratch
  buffer, `modifiable=false`, `cursorline` on, buffer-local keymaps.
- one autocmd group: `User AwesomeIndexUpdated` re-renders (scheduled),
  `TabEnter` moves cursor to the list whose clone path prefixes the tab's
  `tcd` and expands it.
- highlight groups `AwesomePanelList`/`Section`/`Entry`/`Marker*` defined
  with `default link=` so colorschemes can override.

## Keymaps (BRIEFING.md section 9)

`<CR>` switch/jump, `o` expand/collapse, `/` search, `a e d m s L K c p`
editing/lint/links/repo ops, `R` refresh (works now), `?` help, `q` close.
Not-yet-built actions notify "not available yet".
