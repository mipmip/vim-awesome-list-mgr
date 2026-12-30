# registry Specification

## Purpose

TBD - created by archiving change registry-schema. Update Purpose after archive.

## Requirements

### Requirement: registry.yaml schema

`core/registry.lua` SHALL validate the registry file: `version` must be 1,
`refresh_interval` a duration string, `lists` a sequence of mappings with a
required `repo` ref and optional `name`/`readme`, `discovery` a sequence of
mappings with required `provider` (a known hip short), `owner`, and optional
`topics` (list of strings) and `name_glob`, `exclude` a list of repo refs.
Unknown keys SHALL error with the dotted key path. Missing `version` SHALL
error.

#### Scenario: valid registry

- GIVEN the fixture `registry.yaml` (version 1, one list, empty discovery/exclude)
- WHEN validated
- THEN it returns the parsed table unchanged

#### Scenario: unknown key

- GIVEN `version: 1\nlizts: []`
- WHEN validated
- THEN an error is raised matching "lizts"

#### Scenario: bad version

- GIVEN `version: 2`
- WHEN validated
- THEN an error is raised matching "version"

#### Scenario: bad list entry

- GIVEN `lists: [{ repo: "nope" }]`
- WHEN validated
- THEN an error is raised matching "lists"

### Requirement: merge rules

`registry.merge(explicit, discovered, exclude)` SHALL key lists by repo id:
explicit entries win over discovered ones for the same id, and `exclude`
removes both. The result SHALL be sorted by repo id.

#### Scenario: explicit wins, exclude removes

- GIVEN explicit `[gh:a/one {name: X}]`, discovered `[gh:a/one {name: Y}, gh:b/two]`, exclude `[gh:b/two]`
- WHEN merged
- THEN the result is `[gh:a/one {name: X}]`

### Requirement: registry repo is cloned and pulled at the hip path

`require("awesome").registry()` SHALL resolve the configured registry ref
with hip, clone it with `git clone <url> <path>` when the path does not
exist (creating parent dirs), `git pull --ff-only` when it exists and is
clean, skip the pull when dirty, then parse `<path>/<registry_file>`.

#### Scenario: e2e against fixture remote

- GIVEN a child nvim with fixture env and a registry remote built by
  `fixtures.make_registry`
- WHEN `require("awesome").registry()` runs
- THEN `<fixture home>/gh.mipmip/awesome-registry/registry.yaml` exists
- AND the returned lists contain `gh:mipmip/awesome-nix`
- WHEN it runs again
- THEN no error occurs (pull path)

#### Scenario: dirty registry is not pulled

- GIVEN a cloned registry with an uncommitted change
- WHEN `require("awesome").registry()` runs
- THEN no error occurs and the working copy is untouched

### Requirement: template registry repo

`examples/awesome-registry/` SHALL contain a `registry.yaml` (version 1,
example list, example discovery rule, empty exclude) and a README explaining
the format, ready to push as `mipmip/awesome-registry`.

#### Scenario: example validates

- GIVEN `examples/awesome-registry/registry.yaml`
- WHEN `core/registry.lua` validates it
- THEN no error is raised
