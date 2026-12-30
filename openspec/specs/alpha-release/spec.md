# alpha-release Specification

## Purpose

TBD - created by archiving change alpha-release. Update Purpose after archive.

## Requirements

### Requirement: alpha-release

The plugin SHALL document the 0.1.0-alpha installation, registry, commands, editing and release bookmark.

#### Scenario: alpha-release

- WHEN the alpha is installed and the user opens help
- THEN every registered subcommand appears and the example registry validates

### Requirement: Registry startup

The plugin SHALL start one scheduled refresh check and honor a relative README path in the registry.

#### Scenario: Configured README

- WHEN a registry entry specifies LIST.md and the user clones on demand
- THEN the index and switch action use LIST.md and the list is marked cloned
