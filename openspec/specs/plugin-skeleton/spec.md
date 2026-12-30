# plugin-skeleton Specification

## Purpose

TBD - created by archiving change lua-plugin-skeleton. Update Purpose after archive.

## Requirements

### Requirement: Neovim version guard

The plugin SHALL refuse to load on Neovim versions below 0.10 and SHALL
show exactly one message naming the required version.

#### Scenario: Neovim too old

- GIVEN a Neovim with `vim.version().major.minor` below 0.10
- WHEN the plugin loads
- THEN it prints one message containing "0.10" and does not define `:Awesome`

#### Scenario: Neovim 0.10 or newer

- GIVEN Neovim 0.10 or newer
- WHEN the plugin loads
- THEN `:Awesome` is defined and no warning is shown

### Requirement: setup and option validation

The plugin SHALL expose `require("awesome").setup(opts)` which merges
`opts` over the defaults from BRIEFING.md section 4 and validates them.
An unknown key, a wrongly typed value, or an invalid enum value SHALL
raise an error that names the offending key. Calling no setup SHALL
work with defaults.

#### Scenario: valid options

- GIVEN `setup({ registry = "gh:mipmip/awesome-registry", panel = { width = 50 } })`
- WHEN setup runs
- THEN the effective config has both values and all other defaults

#### Scenario: unknown key

- GIVEN `setup({ registri = "gh:mipmip/awesome-registry" })`
- WHEN setup runs
- THEN an error is raised whose message contains "registri"

#### Scenario: wrong type

- GIVEN `setup({ max_jobs = "four" })`
- WHEN setup runs
- THEN an error is raised whose message contains "max_jobs"

#### Scenario: invalid duration

- GIVEN `setup({ refresh_interval = "whenever" })`
- WHEN setup runs
- THEN an error is raised whose message contains "refresh_interval"

### Requirement: :Awesome command

The plugin SHALL define `:Awesome` with subcommand dispatch and
command-line completion. With no argument it SHALL show the available
subcommands. An unknown subcommand SHALL produce an error naming the
subcommand and listing valid ones. In this change the only subcommand
is `panel`, which SHALL report that the panel is not built yet instead
of failing silently.

#### Scenario: completion

- GIVEN the plugin is loaded
- WHEN the user types `:Awesome ` and requests completion
- THEN the offered subcommands include "panel"

#### Scenario: unknown subcommand

- GIVEN the plugin is loaded
- WHEN the user runs `:Awesome frobnicate`
- THEN an error is shown containing "frobnicate" and "panel"

#### Scenario: no argument

- GIVEN the plugin is loaded
- WHEN the user runs `:Awesome`
- THEN the list of subcommands is shown

### Requirement: health check

`:checkhealth awesome` SHALL report the Neovim version and whether
`git`, `jj`, `curl` are on PATH, and whether a hip config file was
found (without printing its contents).

#### Scenario: health report

- GIVEN the plugin is loaded in a child Neovim with a fixture HOME
- WHEN `:checkhealth awesome` runs
- THEN the report contains sections for Neovim, git, jj, curl and hip config

### Requirement: docs

The repo SHALL contain a README.md describing installation, setup and
commands, and `doc/awesome.txt`, a vimdoc file with a `*awesome.txt*`
tag, loadable via `:helptags`.

#### Scenario: helptags

- GIVEN the plugin is installed
- WHEN `:helptags doc` runs on the plugin
- THEN no error is raised and `awesome.txt` appears in tags

### Requirement: legacy scaffold removed

`plugin/awesome-list-mgr.vim`, `autoload/awesome_list_mgr.vim` and
`doc/awesome-list-mgr.txt` SHALL be removed, and the nix
`buildVimPlugin` require check SHALL pass.

#### Scenario: require check

- GIVEN the built plugin
- WHEN nix runs its require check over `lua/awesome/**`
- THEN all modules load without error
