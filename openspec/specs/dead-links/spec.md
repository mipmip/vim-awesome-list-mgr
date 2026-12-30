# dead-links Specification

## Purpose

TBD - created by archiving change dead-links. Update Purpose after archive.

## Requirements

### Requirement: dead-links

The plugin SHALL check links asynchronously with bounded concurrency, progress and session caching.

#### Scenario: dead-links

- WHEN K checks success, missing, slow and HEAD-rejecting endpoints
- THEN only the missing and timed out links appear in quickfix
