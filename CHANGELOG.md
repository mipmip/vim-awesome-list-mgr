# Changelog

All notable changes to this project are documented here. The format follows
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

## [Unreleased]

## [0.1.0-alpha] - 2026-12-30

### Added
- Honor custom README paths on refresh and index newly cloned lists on switch.

- Inspect status, commit tracked changes and push Git or jj lists. Background Git commands disable authentication prompts.
- Run configurable Markdown checks with L or `:Awesome lint`.
- Check links with K or `:Awesome links`. Broken links appear in quickfix.
- Move entries with m and sort sections with s. Nested bullets stay with their parent.
- Add, edit and delete entries with a, e and d. Save the README to update the index.
- Open a list in its own tab with `:Awesome switch <id>` or press Enter in the panel or search results. Missing lists are cloned on demand.
- Pure Lua plugin skeleton: `require("awesome").setup()`, the `:Awesome`
  command with subcommand dispatch and completion, `:checkhealth awesome`,
  a Neovim 0.10 version guard, README and vimdoc. The old Vimscript
  scaffold is removed.
- Internal: reusable test fixtures (fake HOME, hip config, bare git repos,
  registry repo, child nvim starter, local http server) under
  `tests/helpers/`.
- The plugin reads hip's `config.yaml` itself and resolves each list's
  clone path, clone URL and VCS (git or jj) exactly like hip's
  `internal/clonepath`, including per-provider `clone_pattern_tpl` and
  `vcs_rules`. A minimal YAML reader lives in `lua/awesome/core/yaml.lua`.
- The central registry repo (default `gh:mipmip/awesome-registry`) is
  cloned and pulled at its hip path and its `registry.yaml` validated
  (lists, discovery, exclude). `require("awesome").registry()` returns
  the merged list. Template in `examples/awesome-registry/`.
- Discovery of awesome lists via the GitHub, Codeberg/Forgejo and GitLab
  APIs (topic or name-glob rules from the registry), with pagination and
  token auth through `gh` or the hip provider's `auth.env`.
  `require("awesome").discover()` returns the merged list.
- Async job queue (`lua/awesome/core/jobs.lua`, bounded concurrency) and
  VCS operations (`lua/awesome/core/vcs.lua`): clone (git or colocated jj),
  pull only when clean, status (not_cloned/clean/dirty/ahead), commit and
  push, each sync or async via callback.
- Internal: awesome README parser (`lua/awesome/core/parser.lua`) producing
  sections and entries with 1-based line numbers.
- Index cache (`lua/awesome/core/index.lua`) at
  `stdpath("cache")/awesome/index.json`, written atomically and version-checked;
  a corrupt or old-version index is rebuilt. `core/fuzzy.lua` ranks flat index
  items with `vim.fn.matchfuzzypos`.
- Fuzzy search picker (`:Awesome search [query]`, `/` in the panel): floating
  prompt + ranked results over every list, section and entry with matched-char
  highlighting (`AwesomePickerMatch`), `<C-n>`/`<C-p>`/arrows to move, `<CR>` to
  select, `<Esc>` to close; `core/fuzzy.rank_pos` ranks in one batched
  `matchfuzzypos` call.
- Side panel (`:Awesome` or `:Awesome panel` toggles a scratch split on
  `panel.side`/`panel.width`) rendering the index as a list > section > entry
  tree with status markers, expand/collapse (`o`), help (`?`), refresh
  (`R`), close (`q`), re-render on `User AwesomeIndexUpdated` keeping cursor
  and expanded state, and follow-the-active-list on `TabEnter`. Keymaps for
  later milestones answer "not available yet". Highlight groups
  `AwesomePanelList`/`Section`/`Entry` with default links.
- Refresh pipeline (`lua/awesome/core/refresh.lua`), fully async through the
  job queue: pull registry, discovery, clone missing lists (when `auto_clone`),
  pull clean clones, parse READMEs, write the index, then fire `User
  AwesomeIndexUpdated`. `require("awesome").refresh(cb?)`,
  `:Awesome refresh`, `require("awesome").index()`, and an hourly timer that
  refreshes when the index is older than `refresh_interval`.
