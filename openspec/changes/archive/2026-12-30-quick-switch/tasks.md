# Tasks: quick-switch

- [x] `lua/awesome/switch.lua` + `require("awesome").switch` + `:Awesome switch <id>` with id completion
- [x] panel `<CR>` and picker `<CR>` call switch
- [x] `tests/e2e/test_switch.lua` (new tab, reuse tab + jump, on-demand clone, panel enter, picker select, completion)
- [x] CHANGELOG entry
- [x] Verify: `scripts/test.sh --coverage`, `scripts/coverage-gate.sh`, `stylua --check`, `nix flake check` all pass
