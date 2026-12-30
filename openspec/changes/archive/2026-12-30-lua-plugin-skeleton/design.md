# Design: lua-plugin-skeleton

## Layout

```
plugin/awesome.lua          version guard, then require("awesome").init()
lua/awesome/init.lua        M.setup(), M.command(), health hook
lua/awesome/config.lua      defaults table, deep merge, validation
lua/awesome/command.lua     :Awesome dispatcher, subcommand registry, completion
lua/awesome/health.lua      checkhealth provider
lua/awesome/util.lua         small shared helpers (notify, executable check)
doc/awesome.txt             vimdoc
tests/unit/test_config.lua  validation and merge
tests/unit/test_command.lua dispatch and completion
tests/e2e/test_skeleton.lua child nvim: setup, :Awesome, :Awesome panel
```

## Decisions

- `plugin/awesome.lua` is the only Vimscript-free entry: one guard line
  in Lua, because a plugin file may be Lua since Neovim 0.9.
- The version guard lives in `plugin/awesome.lua`, not in `init.lua`,
  so a direct `require("awesome")` in a too-old Neovim still warns once.
- `config.lua` keeps defaults as a plain nested table. Validation walks
  the user table and reports the first offending key as
  `awesome: invalid option "panel.width": expected number, got string`.
  Types are checked per key via a small spec table, not a generic schema,
  to keep error messages precise.
- `command.lua` holds a subcommand table: name -> { run(args), complete() }.
  `:Awesome` with no args prints the names. Completion is a
  `getcompletion` function passed to `vim.api.nvim_create_user_command`.
  Subcommands added later (search, refresh, ...) register in one table;
  the e2e test asserts every registered subcommand appears in `doc/awesome.txt`.
- `panel` in this change answers with a notification "panel not built yet"
  (the real panel is milestone 04).
- health.lua uses `vim.health.start/report_info/report_warn` when
  available (0.10+) and checks executables with `vim.fn.executable()`.
  Hip config detection reuses the search order from BRIEFING.md section 5
  but only checks existence, not parsing (that is epic
  vim-awesome-list-mgr-w1at).
- Tests: mini.test. Unit tests call the pure functions directly. The e2e
  test starts `MiniTest.new_child_neovim()` with `tests/minimal_init.lua`
  and a fixture HOME from `tests/helpers/fixtures.lua` (created by the
  sibling epic; for this change a tiny inline helper that makes a temp
  HOME is enough, and fixtures.lua will absorb it).

## Test plan

- test_config.lua: defaults applied, deep merge of panel opts, unknown
  key error names the key, wrong type names the key, bad
  refresh_interval rejected, registry must be a string of form
  `<short>:<owner>/<repo>`.
- test_command.lua: dispatch calls the right subcommand, unknown
  subcommand error, completion contains registered names, no-arg lists
  subcommands.
- test_skeleton.lua (e2e): child nvim loads plugin, `require("awesome").setup({})`
  works, `:Awesome` runs, `:Awesome panel` notifies, `:Awesome bogus`
  errors, `:checkhealth awesome` output contains "Neovim".
