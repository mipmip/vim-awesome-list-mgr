# Tasks: search-picker

- [x] `fuzzy.rank_pos` + unit tests (positions, case, limit, 20k perf)
- [x] `lua/awesome/picker.lua` (float, prompt, results, highlight, keys) + `:Awesome search [query]` + `/` in panel
- [x] `tests/e2e/test_picker.lua` (open, type, select, esc, empty index, initial query, screenshot)
- [x] CHANGELOG entry
- [x] Verify: `scripts/test.sh --coverage`, `scripts/coverage-gate.sh`, `stylua --check`, `nix flake check` all pass
