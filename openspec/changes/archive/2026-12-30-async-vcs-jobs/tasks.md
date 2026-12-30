# Tasks: async-vcs-jobs

- [x] `lua/awesome/core/jobs.lua` + `tests/unit/test_jobs.lua` (faked transport: concurrency bound, scheduled callbacks, wait_all)
- [x] `lua/awesome/core/vcs.lua` + `tests/unit/test_vcs.lua` (git + jj clone/pull/status/commit/push against fixture remotes)
- [x] registry.ensure_cloned delegates to vcs
- [x] `tests/e2e/test_vcs.lua` (child: async clone with callback, then status)
- [x] CHANGELOG entry
- [x] Verify: `scripts/test.sh --coverage`, `scripts/coverage-gate.sh`, `stylua --check`, `nix flake check` all pass
