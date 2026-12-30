# list-lint Specification

## Purpose

TBD - created by archiving change list-lint. Update Purpose after archive.

## Requirements

### Requirement: list-lint

The plugin SHALL lint Markdown entries, descriptions, order, duplicate URLs, heading levels and contents.

#### Scenario: list-lint

- WHEN L checks a list with unsorted entries
- THEN quickfix identifies the file, line and order rule unless disabled
