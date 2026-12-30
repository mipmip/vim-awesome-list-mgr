# switch Specification

## Purpose

TBD - created by archiving change quick-switch. Update Purpose after archive.

## Requirements

### Requirement: switch API

`require("awesome").switch(id, line?)` SHALL open the list in its own tab:
reuse a tab whose `tcd` is the clone path when one exists, otherwise
`:tabnew` + `:tcd` into the clone + edit the README. When `line` is given
the cursor SHALL be placed on that line. When the list is not cloned yet it
SHALL be cloned first (on demand), then opened.

#### Scenario: new tab

- GIVEN an indexed, cloned list and no tab for it
- WHEN `switch("gh:mipmip/awesome-nix")` runs
- THEN a new tab exists with `tcd` equal to the clone path and the README
  is open in it

#### Scenario: reuse tab and jump

- GIVEN an existing tab whose `tcd` is the clone path
- WHEN `switch("gh:mipmip/awesome-nix", 6)` runs
- THEN that tab is focused and the cursor is on line 6, no new tab is created

#### Scenario: on-demand clone

- GIVEN an indexed but not cloned list and `auto_clone` off
- WHEN `switch(id)` runs
- THEN the list is cloned and opened

### Requirement: command and completion

`:Awesome switch <id>` SHALL call `switch(id)`; completion SHALL offer the
list ids from the index.

#### Scenario: completion

- GIVEN an index with two lists
- WHEN completing `:Awesome switch gh:`
- THEN the list ids starting with `gh:` are offered

### Requirement: panel and picker integration

`<CR>` on a list/section/entry node in the panel and `<CR>` on a result in
the picker SHALL call `switch(list_id, line)`.

#### Scenario: panel enter

- GIVEN the panel open with the cursor on a section
- WHEN `<CR>` is pressed
- THEN the list opens in a tab and the cursor is on the section line
