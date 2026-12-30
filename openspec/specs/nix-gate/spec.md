# nix-gate Specification

## Purpose

TBD - created by archiving change nix-gate-verified. Update Purpose after archive.

## Requirements

### Requirement: all systems evaluate

`nix flake show --all-systems` SHALL list `packages`, `checks`, `apps` and
`devShells` for x86_64-linux, aarch64-linux, x86_64-darwin and
aarch64-darwin.

#### Scenario: four systems

- GIVEN the repo
- WHEN `nix flake show --all-systems` runs
- THEN all four system names appear under checks and packages

### Requirement: package builds and requires cleanly

`nix build .#default` SHALL produce a vim plugin whose require check passes
for every module under `lua/awesome/`.

#### Scenario: require check

- GIVEN the built plugin
- WHEN nix runs its require check
- THEN zero modules fail

### Requirement: gate fails on a failing test

Adding a deliberately failing mini.test case SHALL make
`nix flake check` fail at `checks.<system>.tests`.

#### Scenario: red gate

- GIVEN a test file with one failing expectation, formatted with stylua
- WHEN `nix flake check` runs
- THEN the tests check fails
- WHEN the file is removed
- THEN `nix flake check` passes again
