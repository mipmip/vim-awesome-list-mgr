# awesome.nvim

Manage all your awesome-list repositories from Neovim. A side panel
navigates list > section > entry, a fuzzy search spans every list, and
picking a result switches to the list in its own tab. Lists are cloned
automatically at the location [hip](https://github.com/mipmip/hip)
assigns them, and a central registry repo says which lists exist. Entries
can be edited, linted, link-checked, committed and pushed from the panel.

Pure Lua. Neovim >= 0.10. No runtime plugin dependencies.

## Requirements

- Neovim >= 0.10
- `git` and optionally `jj` (per hip's `clone_vcs` / `vcs_rules`)
- `curl`
- a hip config at `~/.config/hip/config.yaml` so clone locations match hip

## Install

With lazy.nvim:

```lua
{
  "mipmip/vim-awesome-list-mgr",
  config = function()
    require("awesome").setup({
      registry = "gh:mipmip/awesome-registry",
    })
  end,
}
```

With nix, add the flake output `packages.<system>.default` of this repo to
your plugin list. For Home Manager with a flake input named `awesome`:

```nix
programs.neovim.plugins = [
  inputs.awesome.packages.${pkgs.stdenv.hostPlatform.system}.default
];
```

Pin the input to `github:mipmip/vim-awesome-list-mgr/v0.1.0-alpha`.

## Setup

```lua
require("awesome").setup({
  registry = "gh:mipmip/awesome-registry", -- registry repo ref
  registry_file = "registry.yaml",         -- config file inside the registry
  refresh_interval = "24h",                -- index refresh cadence
  auto_clone = true,                        -- clone missing lists on refresh
  max_jobs = 4,                            -- concurrent clone/pull jobs
  clone_url_template = nil,                -- test hook, e.g. "file:///fx/{owner}/{repo}.git"
  panel = { side = "left", width = 40 },
  link_check = { timeout = 10, concurrency = 8 },
  lint = { disable = {} },
})
```

Run `:checkhealth awesome` to verify the environment.

## Commands

| Command              | Action                                  |
|----------------------|-----------------------------------------|
| `:Awesome`           | toggle the side panel                   |
| `:Awesome panel`     | toggle the side panel                   |
| `:Awesome search`    | fuzzy search over all lists and entries |
| `:Awesome switch ID` | switch to a list in its own tab         |
| `:Awesome refresh`   | rebuild the index                       |
| `:Awesome lint`      | lint the current list into quickfix     |
| `:Awesome links`     | check links of the current list         |
| `:Awesome status`    | repo status of the current list         |
| `:Awesome commit`    | commit the current list                 |
| `:Awesome push`      | push the current list                   |

See `:help awesome.txt` for the full reference and panel keymaps.

## Registry

The registry is a git repo (default `gh:mipmip/awesome-registry`) with a
`registry.yaml` listing your lists and optional discovery rules. The
plugin clones it like any list and refreshes a local index cache. See
[the example registry](examples/awesome-registry/) for the format.

Create a repository called `awesome-registry`, copy the example
`registry.yaml` to its root, replace the owner and lists, then commit and
push. Use `discovery: []` for an explicit list without API lookups.
Set `registry` in setup to `gh:YOUR-OWNER/awesome-registry`.

A minimal hip config for SSH in `~/.config/hip/config.yaml` is:

```yaml
base_dir: "~"
clone_vcs: git
providers:
  - short: gh
    type: github
    web_url: https://github.com
    clone_protocol: ssh
```

Load your SSH key into the agent before starting Neovim. Check access
with `git ls-remote git@github.com:YOUR-OWNER/awesome-registry.git HEAD`.
Run `:Awesome refresh` and open `:Awesome`.

## Panel and search

A panel with Tools expanded looks like this:

```text
Awesome Nix  *
  Tools  (2)
    alejandra - Format Nix files.
    nixfmt - Format Nix expressions.
  Libraries  (1)
```

Search for `nixfmt` with `:Awesome search nixfmt`:

```text
nixfmt
Awesome Nix / Tools / nixfmt
```

Press Ctrl-n or Ctrl-p to move between results, Enter to jump and Esc to close.

| Panel keys     | Action                                             |
|----------------|----------------------------------------------------|
| Enter, o, /    | Jump, expand or collapse, search                   |
| a, e, d        | Add, edit or confirm deletion                      |
| m, s           | Move an entry or sort the section                  |
| L, K           | Lint or check links in quickfix                    |
| c, p           | Commit the working copy or push                    |
| R, ?, q        | Refresh, show help or close                        |

A question mark marks a missing clone, a star marks uncommitted repository
changes on disk and a plus marks local commits ahead of the remote.
Save README edits with `:write` before the next panel edit. Use `u` to undo.
Review all changes before committing. Git includes tracked changes across
the repository. jj commits the working copy.

## Development

```bash
nix develop                # dev shell with an isolated nvim
nvim                       # dev editor, plugin loaded from $PWD
scripts/test.sh            # mini.test suites
nix flake check            # package, format, tests, coverage gate
```

## License

MIT
