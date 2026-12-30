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
your plugin list.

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
| `:Awesome panel`     | open the side panel                     |
| `:Awesome search`    | fuzzy search over all lists and entries |
| `:Awesome switch`    | switch to a list in its own tab         |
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
[BRIEFING.md](./BRIEFING.md) for the format.

## Development

```bash
nix develop                # dev shell with an isolated nvim
nvim                       # dev editor, plugin loaded from $PWD
scripts/test.sh            # mini.test suites
nix flake check            # package, format, tests, coverage gate
```

## License

MIT
