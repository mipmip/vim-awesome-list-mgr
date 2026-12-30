# Tasks: hip-clone-paths

- [x] `lua/awesome/core/yaml.lua` + `tests/unit/test_yaml.lua` (incl. parsing `tests/fixtures/hip-config.example.yaml`)
- [x] `lua/awesome/core/template.lua` + `tests/unit/test_template.lua`
- [x] `lua/awesome/core/repo_ref.lua` + `tests/unit/test_repo_ref.lua`
- [x] `lua/awesome/core/hip.lua` (discovery, resolve path/url/vcs) + `tests/unit/test_hip.lua` mirroring hip's clonepath tests
- [x] `M.hip()` accessor in init.lua
- [x] `tests/e2e/test_hip.lua`: child nvim with fixture env resolves refs under fixture home
- [x] CHANGELOG entry
- [x] Verify: `scripts/test.sh --coverage`, `scripts/coverage-gate.sh`, `stylua --check`, `nix flake check` all pass
