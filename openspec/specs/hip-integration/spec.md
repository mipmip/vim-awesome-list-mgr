# hip-integration Specification

## Purpose

TBD - created by archiving change hip-clone-paths. Update Purpose after archive.

## Requirements

### Requirement: YAML reader

`core/yaml.lua` SHALL parse the subset used by hip configs and registry
files: block mappings, block sequences (including sequences of mappings),
flow sequences `[a, b]`, single/double quoted scalars, plain scalars,
comments, booleans, null (`~`, `null`) and integers. It SHALL parse
`tests/fixtures/hip-config.example.yaml` without error and SHALL reject
malformed input with an error naming the line number.

#### Scenario: hip example config parses

- GIVEN `tests/fixtures/hip-config.example.yaml`
- WHEN `yaml.parse_file` reads it
- THEN `base_dir` is `~`, `clone_pattern_tpl` contains `{{.Short}}`,
  and the `providers` sequence has a provider with `short == "gh"`,
  `clone_protocol == "ssh"`, `include_forks == true`,
  `include_archived == false` and a `vcs_rules` flow-free sequence

#### Scenario: malformed yaml errors with line number

- GIVEN a string `"a: [1, 2\nb: 2"`
- WHEN parsed
- THEN an error is raised matching "line 1"

### Requirement: clone path rendering

`core/hip.lua` SHALL resolve a repo ref to its clone path exactly like
hip's `clonepath.RenderFor`: per-provider `clone_pattern_tpl` wins over
the global one (default `{{.BaseDir}}/{{.Short}}.{{.OwnerLower}}/{{.Repo}}`),
fields are `BaseDir Provider Type Short Host Owner OwnerLower Repo
RepoLower`, `~` expands to `$HOME`, the result is cleaned and absolute,
and a rendered path outside `base_dir` is an error.

#### Scenario: default template

- GIVEN a github provider with short `gh`, base_dir `/home/pim`
- WHEN resolving `gh:TechNative-B-V/foo`
- THEN the path is `/home/pim/gh.technative-b-v/foo`

#### Scenario: escaping base_dir is an error

- GIVEN `clone_pattern_tpl: "{{.BaseDir}}/../escape"`
- WHEN resolving any repo
- THEN an error is raised mentioning "escapes base_dir"

#### Scenario: unknown template field errors

- GIVEN `clone_pattern_tpl: "{{.Bogus}}"`
- WHEN rendering
- THEN an error is raised naming "Bogus"

### Requirement: repo refs

`core/repo_ref.lua` SHALL parse `<short>:<owner>/<repo>` where short is
alphanumeric and owner/repo match `[%w_.-]+`. An unknown short passed to
`hip.provider_for` SHALL error and list the known short codes.

#### Scenario: parse and format

- GIVEN `"gh:mipmip/awesome-nix"`
- WHEN parsed and formatted back
- THEN the string is unchanged

#### Scenario: invalid ref

- GIVEN `"gh:mipmip"`
- WHEN parsed
- THEN an error is raised

### Requirement: VCS resolution

`core/hip.lua` SHALL resolve the VCS for a repo as hip does: first matching
`vcs_rules` entry (glob on `owner/repo`, `*` and `?` supported), then
provider `clone_vcs`, then global `clone_vcs`, then `git`.

#### Scenario: vcs_rules first match wins

- GIVEN vcs_rules `[{match = "mipmip/dotfiles", vcs = "jj"}, {match = "mipmip/*", vcs = "git"}]`
- WHEN resolving `gh:mipmip/dotfiles`
- THEN vcs is `jj`
- WHEN resolving `gh:mipmip/other`
- THEN vcs is `git`

### Requirement: clone URL

`core/hip.lua` SHALL build the clone URL from the provider `web_url` host
and `clone_protocol`: ssh gives `git@<host>:<owner>/<repo>.git`, https
gives `https://<host>/<owner>/<repo>.git`. The setup option
`clone_url_template` SHALL override this, rendered with `{short}`,
`{owner}`, `{repo}`, `{host}`.

#### Scenario: ssh and https

- GIVEN host `github.com`, protocol `ssh`
- THEN the URL is `git@github.com:mipmip/awesome-nix.git`
- GIVEN protocol `https`
- THEN the URL is `https://github.com/mipmip/awesome-nix.git`

#### Scenario: template override

- GIVEN `clone_url_template = "file:///fx/{owner}/{repo}.git"`
- WHEN resolving `gh:mipmip/awesome-nix`
- THEN the URL is `file:///fx/mipmip/awesome-nix.git`

### Requirement: config discovery

`core/hip.lua` SHALL find the hip config in this order: the `hip_config`
setup option, `$XDG_CONFIG_HOME/hip/config.yaml`, `~/.config/hip/config.yaml`.
A missing file SHALL error with the searched paths.

#### Scenario: fixture child

- GIVEN a child nvim with fixture env (XDG_CONFIG_HOME set to the fixture)
- WHEN the plugin loads hip config without `hip_config` option
- THEN the fixture config is used and `gh:mipmip/awesome-nix` resolves to
  `<fixture home>/gh.mipmip/awesome-nix`
