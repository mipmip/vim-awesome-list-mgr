# picker Specification

## Purpose

TBD - created by archiving change search-picker. Update Purpose after archive.

## Requirements

### Requirement: opening

`:Awesome search [query]` SHALL open a floating window with a prompt line
(`> `, insert mode) pre-filled with the optional query, and `/` in the panel
SHALL open the same picker. With no index the results area SHALL show a
"no lists indexed yet" hint without error.

#### Scenario: open with initial query

- GIVEN an indexed child nvim
- WHEN `:Awesome search nixfmt` runs
- THEN the prompt line contains "nixfmt" and the results are already
  filtered

### Requirement: ranking and display

On every change to the prompt the results SHALL be re-ranked over
`index.flat_items` with `vim.fn.matchfuzzypos` (case-insensitive, limit
100). Each result line SHALL show kind, list, section path, entry name and
description; matched characters SHALL be highlighted with the
`AwesomePickerMatch` highlight group (default link `Search`).

#### Scenario: typing filters and highlights

- GIVEN the picker open with an indexed index
- WHEN the query is "nixfmt"
- THEN the first result is the nixfmt entry and its matched chars carry
  `AwesomePickerMatch`

### Requirement: selection keys

`<C-n>`/`<Down>` SHALL move the selection down, `<C-p>`/`<Up>` up, `<CR>`
SHALL select the highlighted result (via `require("awesome").switch` when
available, otherwise a "not available yet" notification), `<Esc>` SHALL
close the picker.

#### Scenario: select

- GIVEN the picker open with results
- WHEN `<CR>` is pressed
- THEN the picker closes and the selection is passed to the switch API

### Requirement: responsiveness

Ranking 20k items per keystroke SHALL complete in under 50 ms (measured in
a unit test).

#### Scenario: 20k items

- GIVEN 20k flat items
- WHEN ranked with a query
- THEN the call returns in under 50 ms
