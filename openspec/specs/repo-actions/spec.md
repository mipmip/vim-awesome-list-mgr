# repo-actions Specification

## Purpose

TBD - created by archiving change repo-actions. Update Purpose after archive.

## Requirements

### Requirement: repo-actions

The plugin SHALL show repository status and commit and push selected lists using Git or jj.

#### Scenario: repo-actions

- WHEN c commits a tracked change and p pushes to a local bare remote
- THEN the remote contains the commit and the panel shows a clean list
