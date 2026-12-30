# discovery Specification

## Purpose

TBD - created by archiving change forge-discovery. Update Purpose after archive.

## Requirements

### Requirement: http transport

`core/http.lua` SHALL provide `request(method, url, opts)` returning
`{ status, headers, body }` via curl (`-sS -D - -o body --max-time`), with
`opts.headers`, `opts.timeout`, `opts.body`. The module-level `transport`
field, when set to a table with `request`, SHALL be used instead of curl.

#### Scenario: real request against local server

- GIVEN `fixtures.start_http_server()`
- WHEN `http.request("GET", srv.url .. "/ok")` runs
- THEN status is 200 and body is "ok"
- WHEN requesting `/missing`
- THEN status is 404

#### Scenario: timeout

- GIVEN the local server's `/slow` route (30s) and `opts.timeout = 1`
- WHEN requested
- THEN an error or status 0 is returned within about 2 seconds

#### Scenario: canned transport

- GIVEN `http.transport = fixtures.canned({ ["GET https://x"] = { status = 200, body = "y" } })`
- WHEN `http.request("GET", "https://x")` runs
- THEN status 200, body "y", and curl is not invoked

### Requirement: github discovery

For a rule with `provider: gh`, the plugin SHALL list the owner's repos on
`api_url` (users or orgs endpoint), follow `Link: rel="next"` pages, and
authenticate with a Bearer token from `gh auth token` or the provider's
`auth.env`. It SHALL keep repos matching the rule's `topics` or `name_glob`,
and SHALL skip archived repos and forks unless the provider's
`include_archived` / `include_forks` allow them.

#### Scenario: github pages and topic match

- GIVEN canned pages where page 1 has a `Link: <...page=2>; rel="next"` header
  and contains `awesome-nix` (topic awesome-list) and `dotfiles` (no match)
- WHEN discovering rule `{ provider = "gh", owner = "mipmip", topics = { "awesome-list" } }`
- THEN the result contains only `gh:mipmip/awesome-nix`

#### Scenario: name glob match

- GIVEN repos named `awesome-foo` and `bar`, rule `name_glob = "awesome-*"`
- THEN only `awesome-foo` is kept

### Requirement: codeberg and gitlab discovery

Codeberg (Forgejo) SHALL use `<web_url>/api/v1/users/<owner>/repos` with
`limit=50&page=N` until a short page or `X-Total-Count` is reached, token
`Authorization: token <env>`. GitLab SHALL use `<web_url>/api/v4/users/<o>/projects`
or `/groups/<o>/projects` following the `X-Next-Page` header, token
`PRIVATE-TOKEN`. Topic filtering is the same (`topics` field).

#### Scenario: forgejo pagination

- GIVEN canned Forgejo pages of 50, 50, 3 items with `X-Total-Count: 103`
- WHEN discovering
- THEN all 103 repos are considered and matching ones returned

### Requirement: failure keeps last known result

`require("awesome").discover()` SHALL catch per-rule errors, notify once,
and continue with the other rules; when all fail it SHALL return an empty
list and set a flag `partial = true` on the result.

#### Scenario: one rule fails

- GIVEN two rules, one with an unmapped canned URL
- WHEN discover runs
- THEN the other rule's results are returned and the error is reported once

### Requirement: repo id format

Discovered entries SHALL use the hip short code of the rule's provider:
`gh:mipmip/awesome-nix`, `cb:owner/name`, `gl:owner/name`.

#### Scenario: short codes

- GIVEN discovery on cb and gl rules
- THEN result ids start with `cb:` and `gl:` respectively
