# Proposal: hip-clone-paths

Epic bean: [.beans/vim-awesome-list-mgr-w1at--hip-config-and-clone-paths.md](../../../.beans/vim-awesome-list-mgr-w1at--hip-config-and-clone-paths.md)
Milestone: 02 Registry and hip integration (vim-awesome-list-mgr-syac)

## What

Implement the hip integration from BRIEFING.md section 5 in pure Lua
under `lua/awesome/core/`:

- `core/yaml.lua`: minimal YAML reader (block mappings, block sequences,
  flow sequences, quoted/plain scalars, comments, booleans, numbers)
- `core/template.lua`: Go `text/template` `{{.Field}}` subset with all nine
  clonepath fields; unknown field or other syntax is an error
- `core/repo_ref.lua`: parse/format `<short>:<owner>/<repo>`
- `core/hip.lua`: locate and parse the hip config, resolve base_dir,
  per-provider template override, clone path (with `~` expansion, cleaning
  and base_dir containment), VCS (`vcs_rules` glob first, then provider,
  then global `clone_vcs`, then git), and clone URL (ssh/https from
  `web_url` host and `clone_protocol`, or `clone_url_template` override)

Reference: `~/gh.mipmip/hip/internal/clonepath/clonepath.go` and
`~/gh.mipmip/hip/config.example.yaml` (copied to `tests/fixtures/`).

## Why

The plugin must clone every awesome list exactly where hip would put it,
so users get one uniform layout. Duplicating hip's rules in Lua keeps the
plugin dependency-free; the unit tests mirror hip's own clonepath tests.

## Out of scope

Actually cloning (epic vim-awesome-list-mgr-5llk), registry loading
(vim-awesome-list-mgr-4jex), discovery (vim-awesome-list-mgr-05c4).
