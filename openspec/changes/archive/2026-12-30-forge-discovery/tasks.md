# Tasks: forge-discovery

- [x] `lua/awesome/core/http.lua` + `tests/unit/test_http.lua` (local server: 200/404/timeout; canned transport override)
- [x] `lua/awesome/core/discovery.lua` (github/forgejo/gitlab + pagination + topic/glob filter) + `tests/unit/test_discovery.lua`
- [x] `M.discover()` in init.lua + `tests/e2e/test_discovery.lua`
- [x] CHANGELOG entry
- [x] Verify: `scripts/test.sh --coverage`, `scripts/coverage-gate.sh`, `stylua --check`, `nix flake check` all pass
