# Tasks: registry-schema

- [x] `lua/awesome/core/registry.lua`: validate, merge, ensure_cloned, load + unit tests `tests/unit/test_registry.lua`
- [x] `M.registry()` in `lua/awesome/init.lua`
- [x] `tests/e2e/test_registry.lua`: child clones/pulls fixture registry, dirty case
- [x] `examples/awesome-registry/` template repo
- [x] CHANGELOG entry
- [x] Verify: `scripts/test.sh --coverage`, `scripts/coverage-gate.sh`, `stylua --check`, `nix flake check` all pass
