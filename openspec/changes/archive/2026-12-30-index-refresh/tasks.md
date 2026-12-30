# Tasks: index-refresh

- [x] `lua/awesome/core/index.lua` + `tests/unit/test_index.lua`
- [x] `lua/awesome/core/fuzzy.lua` + `tests/unit/test_fuzzy.lua`
- [x] `lua/awesome/core/refresh.lua` (pipeline, stale check, timer) + `M.refresh`/`M.index` in init + `:Awesome refresh`
- [x] `tests/e2e/test_index.lua` (fresh refresh clones+indexes, autocmd, dirty list, auto_clone off, stale check)
- [x] CHANGELOG entry
- [x] Verify: `scripts/test.sh --coverage`, `scripts/coverage-gate.sh`, `stylua --check`, `nix flake check` all pass
