# Tasks: lua-plugin-skeleton

- [x] Remove `plugin/awesome-list-mgr.vim`, `autoload/awesome_list_mgr.vim`, `doc/awesome-list-mgr.txt`
- [x] Add `plugin/awesome.lua` with the Neovim 0.10 guard
- [x] Add `lua/awesome/init.lua`, `config.lua`, `command.lua`, `health.lua`, `util.lua`
- [x] Add `tests/unit/test_config.lua` (merge, defaults, key/type/duration errors)
- [x] Add `tests/unit/test_command.lua` (dispatch, unknown subcommand, completion)
- [x] Add `tests/e2e/test_skeleton.lua` (child nvim: setup, :Awesome, panel stub, checkhealth)
- [x] Rewrite `README.md`; add `doc/awesome.txt` and verify `:helptags` is clean
- [x] Add CHANGELOG entry under Unreleased
- [x] Verify: `scripts/test.sh --coverage` passes, `scripts/coverage-gate.sh` passes, `stylua --check lua tests plugin` passes, `nix flake check` passes
