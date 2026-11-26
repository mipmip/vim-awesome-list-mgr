# Briefing: awesome.nvim (vim-awesome-list-mgr)

This is the design for the PoC. It records the decisions Pim made before
the build started. An agent building an epic reads this first, then the
bean, then writes an OpenSpec proposal. When the briefing and a bean
disagree, the bean wins for its own scope; record the deviation in the
proposal's design.md.

## 1. Goal

A Neovim plugin to manage all of Pim's awesome-list repositories from one
place:

- a side panel with full navigation: list > section > entry
- a central registry repo that says which awesome lists exist
- a cached index, refreshed periodically, that feeds panel and search
- fuzzy search over every list, section and entry
- quick switch to a list from panel or search
- automatic cloning at the location hip would use
- editing, linting, link checking and commit/push from the panel

The PoC must be good enough to serve as the alpha base for later work.

## 2. Fixed decisions

| Topic           | Decision                                                      |
|-----------------|---------------------------------------------------------------|
| Editor          | Neovim only (>= 0.10). Vim support is dropped.                 |
| Language        | Pure Lua. No runtime plugin dependencies.                      |
| Lua module      | `require("awesome")`                                           |
| Command         | `:Awesome <subcommand>` with completion                        |
| Clone location  | Plugin reads hip's config and renders `clone_pattern_tpl`      |
| VCS per clone   | Follows hip `clone_vcs` and `vcs_rules` (git or jj colocated)  |
| Registry        | Repo `gh:mipmip/awesome-registry`, file `registry.yaml`        |
| Registry model  | Explicit list plus discovery rules                             |
| Discovery       | GitHub, Codeberg/Forgejo and GitLab                            |
| Index           | Local JSON cache under `stdpath("cache")/awesome/`             |
| Auto-clone      | On every index refresh, and on demand when switching           |
| Switch          | Open README in a tab (reuse if open), `:tcd` into the clone    |
| Tests           | mini.test, unit + e2e, headless, no network                    |
| Coverage        | luacov; >= 70% overall, >= 80% on `lua/awesome/core/`          |
| Nix             | Plain nix flake, no flake-utils, 4 systems                     |
| VCS of project  | jj, colocated, remote `git@github.com:mipmip/vim-awesome-list-mgr.git` |
| Tracking        | beans for milestones/epics, OpenSpec for changes and tasks     |

The Vimscript scaffold (`plugin/awesome-list-mgr.vim`,
`autoload/awesome_list_mgr.vim`, `doc/awesome-list-mgr.txt`) is replaced
in milestone 01.

## 3. Module layout

```
lua/awesome/
  init.lua            setup(), public API
  config.lua          defaults, validation, merge
  command.lua         :Awesome dispatcher + completion
  health.lua          :checkhealth awesome
  core/               pure logic, no UI; coverage >= 80%
    yaml.lua          minimal YAML reader (hip config, registry.yaml)
    hip.lua           hip config: providers, base_dir, templates, vcs rules
    template.lua      Go text/template subset: {{.Field}}
    repo_ref.lua      parse/format "gh:owner/repo"
    registry.lua      registry.yaml schema + validation
    discovery.lua     forge API clients behind an injectable http layer
    http.lua          curl via vim.system; replaceable in tests
    vcs.lua           async git/jj: clone, pull, status, commit, push
    jobs.lua          job queue with max concurrency
    parser.lua        awesome README parser
    index.lua         build, load, save, query the index
    lint.lua          lint rules
    links.lua         dead-link checker
    edit.lua          entry add/edit/delete/move/sort as text transforms
    fuzzy.lua         ranking over index items (wraps vim.fn.matchfuzzy)
  ui/
    panel.lua         side panel tree
    picker.lua        floating fuzzy search
    switch.lua        tab + tcd switching
    form.lua          prompts for entry editing
    qf.lua            quickfix helpers
```

`core/` must not call UI APIs (`nvim_open_win`, `vim.ui.*`, notifications).
That keeps it unit-testable and is why the coverage bar is higher there.

## 4. Configuration

```lua
require("awesome").setup({
  registry = "gh:mipmip/awesome-registry",
  registry_file = "registry.yaml",
  hip_config = nil,            -- default: $XDG_CONFIG_HOME/hip/config.yaml
  refresh_interval = "24h",    -- overrides registry value when set
  auto_clone = true,
  max_jobs = 4,
  clone_url_template = nil,    -- test hook, e.g. "file:///fx/{owner}/{repo}.git"
  panel = { side = "left", width = 40 },
  link_check = { timeout = 10, concurrency = 8 },
})
```

`clone_url_template` replaces the URL derived from hip's provider
(`web_url` host + `clone_protocol`). Tests use it to clone from local bare
repositories. Placeholders: `{short}`, `{owner}`, `{repo}`, `{host}`.

## 5. hip integration

The plugin reads `~/.config/hip/config.yaml` (respecting
`XDG_CONFIG_HOME`) and mirrors hip's `internal/clonepath` package:

- template fields: `BaseDir Provider Type Short Host Owner OwnerLower Repo RepoLower`
- provider override `clone_pattern_tpl` wins over the global one
- default template: `{{.BaseDir}}/{{.Short}}.{{.OwnerLower}}/{{.Repo}}`
- `Host` comes from the provider `web_url`
- `~` in `base_dir` and in the rendered path expands to `$HOME`
- a rendered path outside `base_dir` is an error
- a missing field or unsupported template syntax is an error
- VCS: `vcs_rules` (first match wins, glob on `owner/name`), then provider
  `clone_vcs`, then global `clone_vcs`, then `git`
- jj clones use `jj git clone --colocate`
- clone URL: ssh `git@<host>:<owner>/<repo>.git`, https
  `https://<host>/<owner>/<repo>.git`

Reference implementation: `~/gh.mipmip/hip/internal/clonepath/clonepath.go`
and `~/gh.mipmip/hip/config.example.yaml`. Use that example file as a test
fixture for the YAML reader.

A repo is referenced as `<short>:<owner>/<repo>`, where `<short>` is the
hip provider `short` code (`gh`, `cb`, `gl`, ...). An unknown short code
is an error that names the available ones.

## 6. Registry

The registry is its own repo, cloned like any list. Its `registry.yaml`:

```yaml
version: 1
refresh_interval: 24h
lists:
  - repo: gh:mipmip/awesome-nix
    name: Awesome Nix          # optional, default: first H1 of README
    readme: README.md          # optional
discovery:
  - provider: gh
    owner: mipmip
    topics: [awesome-list]     # match any topic
    name_glob: "awesome-*"     # or this name glob
exclude:
  - gh:mipmip/awesome-old
```

A discovered repo joins when it has any listed topic or matches
`name_glob`. Explicit entries win over discovered ones for the same repo.
`exclude` removes both. Unknown keys are errors, like in hip.

Forge APIs:

| Provider type | Listing endpoint                    | Auth                        |
|---------------|-------------------------------------|-----------------------------|
| github        | `/users/<o>/repos`, `/orgs/<o>/repos` | `gh auth token`, then env   |
| codeberg      | `/api/v1/users/<o>/repos` (Forgejo) | token env from hip `auth.env` |
| gitlab        | `/api/v4/groups/<o>/projects`, users | token env from hip `auth.env` |

All HTTP goes through `core/http.lua`, so tests inject canned responses.
Discovery failures degrade: keep the last known result, warn once.

## 7. Index

Path: `vim.fn.stdpath("cache") .. "/awesome/index.json"`.

```json
{
  "version": 1,
  "generated_at": "2026-11-27T10:00:00Z",
  "lists": [
    {
      "id": "gh:mipmip/awesome-nix",
      "title": "Awesome Nix",
      "path": "/home/pim/gh.mipmip/awesome-nix",
      "readme": "README.md",
      "vcs": "jj",
      "cloned": true,
      "sections": [
        { "title": "Tools", "level": 2, "line": 12, "parent": null,
          "entries": [
            { "name": "nixfmt", "url": "https://...", "desc": "Formatter.", "line": 14 }
          ] }
      ]
    }
  ]
}
```

Refresh: pull registry, run discovery, clone missing lists when
`auto_clone`, pull existing clones, parse READMEs, write the index
atomically (temp file + rename). A `vim.uv` timer triggers a refresh when
the index is older than `refresh_interval`; it checks on setup and then
every hour. Refresh is async and never blocks the UI. On completion it
fires `User AwesomeIndexUpdated`. A dirty working copy is never pulled.

## 8. README parser

- headings `#`..`######` become sections with level, line and parent
- the "Contents"/"Table of Contents" section is skipped
- entries: `- [Name](url) - Description` and `* [Name](url) — Description`
  variants; description optional; nested bullets become entries of the same
  section
- line numbers are 1-based and point at the entry line
- fenced code blocks are ignored

## 9. UI

Panel (`:Awesome panel`, toggle with `:Awesome`):

| Key     | Action                                      |
|---------|---------------------------------------------|
| `<CR>`  | list: switch; section/entry: switch + jump  |
| `o`     | expand/collapse node                        |
| `/`     | open search                                 |
| `a`     | add entry under current section             |
| `e`     | edit entry                                  |
| `d`     | delete entry (asks first)                   |
| `m`     | move entry to another section               |
| `s`     | sort current section                        |
| `L`     | lint current list into quickfix             |
| `K`     | check links of current list into quickfix   |
| `c`     | commit current list (asks message)          |
| `p`     | push current list                           |
| `R`     | refresh index                               |
| `?`     | help                                        |
| `q`     | close                                       |

Lists show a status marker: not cloned, clean, dirty, ahead. The panel
follows the active list: switching tabs expands the matching list.

Search (`:Awesome search`): floating prompt + result window, ranked with
`vim.fn.matchfuzzy` over `"<list> / <section> / <entry> <desc>"`.
`<CR>` switches and jumps, `<C-n>/<C-p>` move, `<Esc>` closes.

Switch (`:Awesome switch <id>`): reuse a tab whose tcd is the clone,
otherwise `:tabnew` + `:tcd` + edit README; clone first if missing.

## 10. Editing, lint, links, repo ops

Editing works on the README buffer (loaded if needed), so undo works and
the user saves. After a write the list is re-parsed and the index updated
for that list only.

Lint rules (subset of awesome-lint): entry format, description starts
uppercase and ends with a period, no duplicate URLs, alphabetical order
within a section, no skipped heading levels, TOC matches headings.

Link check: async `curl -sIL` (fallback GET on 405) with timeout and
concurrency limits; non-2xx/3xx or timeout goes to quickfix.

Repo ops: status via `jj st`/`git status --porcelain`; commit via
`jj commit -m` / `git commit -am`; push via `jj git push` (bookmark of
`@-` set to the default branch) / `git push`.

## 11. Testing

- mini.test, files in `tests/unit/test_*.lua` and `tests/e2e/test_*.lua`
- e2e runs a child nvim per case with `tests/minimal_init.lua`
- fixtures are built by `tests/helpers/fixtures.lua` in a temp dir: fake
  `HOME`, a hip config, bare git repos with awesome READMEs, a registry
  repo, `clone_url_template` pointing at them
- link checks run against a local `python3 -m http.server`
- discovery uses canned JSON through the injectable http layer
- screenshot assertions (`child.get_screenshot()`) for panel and picker
- no test reaches the network; the nix sandbox enforces this

The e2e suite must prove each user journey from section 1 end to end.

## 12. Nix

`flake.nix`, plain nix, systems `x86_64-linux aarch64-linux x86_64-darwin
aarch64-darwin`:

- `packages.default`: the plugin via `vimUtils.buildVimPlugin`
- `packages.nvim`: nixvim dev editor with the plugin on the runtimepath
- `apps.default`: runs that editor
- `devShells.default`: dev editor, stylua, lua-language-server, jj, git,
  isolated `XDG_*` under `.dev/`, `AWESOME_DEV_PATH=$PWD`
- `checks`: `tests` (unit + e2e + coverage gate), `format` (stylua), `package`

`nix flake check` is the gate that `/mip:ship` runs.

## 13. Out of scope for the PoC

Vim support, Telescope/fzf integration, editing non-README files, creating
new awesome-list repos, a hip subcommand.
