# panel Specification

## Purpose

TBD - created by archiving change side-panel. Update Purpose after archive.

## Requirements

### Requirement: panel window

`:Awesome` (no arguments) and `:Awesome panel` SHALL toggle a scratch
vertical split on `panel.side` with `panel.width` columns. The buffer SHALL
be non-modifiable, named `awesome://panel`, with `cursorline` enabled.

#### Scenario: toggle

- GIVEN the plugin is initialized
- WHEN `:Awesome` runs
- THEN the panel window opens; WHEN `:Awesome` runs again THEN it closes

### Requirement: tree rendering

The panel SHALL render the index as list > section > entry lines, indented
by depth. Lists SHALL show a status marker: `?` not cloned, `*` dirty,
`+` ahead, empty when clean. Sections SHALL show their entry count.
Highlight groups `AwesomePanelList`, `AwesomePanelSection`,
`AwesomePanelEntry` SHALL be defined with default links.

#### Scenario: render index

- GIVEN an index with two lists, one with three sections and entries
- WHEN the panel opens
- THEN the buffer contains the list titles, and after expanding, the
  section and entry labels

#### Scenario: empty index

- GIVEN no index file exists
- WHEN the panel opens
- THEN it shows a "no lists indexed yet" hint and does not error

### Requirement: expand and collapse

`o` SHALL toggle expansion of the node under the cursor. Re-rendering on
`User AwesomeIndexUpdated` SHALL keep the expanded state and restore the
cursor to the same node id when it still exists.

#### Scenario: keep state across refresh

- GIVEN an expanded list and cursor on an entry
- WHEN `User AwesomeIndexUpdated` fires and the panel re-renders
- THEN the list is still expanded and the cursor is on the same entry

### Requirement: keymaps

The panel buffer SHALL map `<CR>`, `o`, `/`, `a`, `e`, `d`, `m`, `s`, `L`,
`K`, `c`, `p`, `R`, `?`, `q`. `R` SHALL run the index refresh. `?` SHALL show
a floating help window listing the keys. `q` SHALL close the panel. All
actions not built yet SHALL notify "not available yet" without error.

#### Scenario: unbuilt action

- GIVEN the panel is open
- WHEN `a` is pressed
- THEN a "not available yet" notification is shown and the panel stays open

### Requirement: follow active list

On `TabEnter`, if the tab's `tcd` is inside a list's clone path, the panel
SHALL expand that list and move the cursor to it.

#### Scenario: follow tab

- GIVEN the panel is open and a tab has `:tcd` inside a list clone
- WHEN that tab is entered
- THEN the panel cursor is on that list, expanded
