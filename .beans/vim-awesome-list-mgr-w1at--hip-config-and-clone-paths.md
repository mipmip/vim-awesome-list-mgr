---
# vim-awesome-list-mgr-w1at
title: hip config and clone paths
status: completed
type: epic
priority: normal
created_at: 2026-11-26T23:30:22Z
updated_at: 2026-12-30T16:10:00Z
parent: vim-awesome-list-mgr-syac
openspec-link: openspec/changes/archive/2026-12-30-hip-clone-paths
---

## Goal
Resolve, for any repo ref like gh:mipmip/awesome-nix, the exact clone path, clone URL and VCS hip would use (BRIEFING.md section 5).

## Acceptance
- core/yaml.lua reads hip's config.example.yaml (copy it into tests/fixtures/) and the registry format: mappings, sequences, scalars, quoted strings, comments, flow sequences
- core/hip.lua finds the config via setup option, then XDG_CONFIG_HOME, then ~/.config/hip/config.yaml
- core/template.lua renders the {{.Field}} subset with all nine fields; missing field and unsupported syntax are errors
- per-provider clone_pattern_tpl overrides the global one; default template matches hip
- ~ expansion, path cleaning, rejection of paths outside base_dir
- VCS resolution: vcs_rules (glob on owner/name, first match), provider clone_vcs, global clone_vcs, git
- clone URL from web_url host and clone_protocol; clone_url_template override
- core/repo_ref.lua parses and formats <short>:<owner>/<repo>; unknown short lists the known ones

## Tests
Unit tests mirroring ~/gh.mipmip/hip/internal/clonepath/clonepath_test.go cases.
