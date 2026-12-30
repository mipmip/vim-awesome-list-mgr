# Proposal: forge-discovery

Epic bean: [.beans/vim-awesome-list-mgr-05c4--discovery-on-github-forgejo-and-gitlab.md](../../../.beans/vim-awesome-list-mgr-05c4--discovery-on-github-forgejo-and-gitlab.md)
Milestone: 02 Registry and hip integration (vim-awesome-list-mgr-syac)

## What

- `core/http.lua`: async-capable curl wrapper via `vim.system` with headers,
  timeout, method, status/headers/body result; a settable `transport` field
  so tests inject `fixtures.canned()` responses.
- `core/discovery.lua`: for each registry `discovery` rule, list the owner's
  repos on the provider's forge API and keep repos matching `topics` or
  `name_glob`, honoring `include_archived` / `include_forks`:
  - github: `/users/<o>/repos` or `/orgs/<o>/repos` on `api_url`
    (default `https://api.github.com`), `Link: rel="next"` pagination,
    token from `gh auth token` then `auth.env`
  - codeberg (Forgejo): `/api/v1/users/<o>/repos` with `limit`/`page`,
    `X-Total-Count` pagination, token from `auth.env`
  - gitlab: `/api/v4/users/<o>/projects` or `/groups/<o>/projects`,
    `X-Next-Page` header pagination, token from `auth.env`
- `require("awesome").discover()` runs all rules and returns
  `{ { repo = "<short>:<owner>/<name>", source = "discovery" }, ... }`.

## Why

The registry's explicit list alone goes stale; discovery keeps the index
current across all forges hip knows.

## Out of scope

Writing results into the index (epic vim-awesome-list-mgr-hsx3); caching
across restarts beyond the index.
