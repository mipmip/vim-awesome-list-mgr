# Tasks: test-fixtures

- [x] Add `tests/helpers/http_server.py` (stdlib server, ephemeral port, routes /ok /missing /teapot /redirect /slow)
- [x] Add `tests/helpers/fixtures.lua` (make_env, make_list_remote, make_registry, default README + registry yaml, start_child/stop_child, start_http_server, canned)
- [x] Add `tests/unit/test_fixtures.lua` self-tests (layout, bare repos, child HOME, http codes, canned transport)
- [x] Add CHANGELOG entry (internal, no user-facing change)
- [x] Verify: `scripts/test.sh --coverage` passes, `scripts/coverage-gate.sh` passes, `stylua --check lua tests plugin` passes, `nix flake check` passes
