# Design: forge-discovery

## Files

```
lua/awesome/core/http.lua        request(), transport override, get_json_pages()
lua/awesome/core/discovery.lua   github(), forgejo(), gitlab(), discover()
lua/awesome/init.lua            M.discover()
tests/unit/test_http.lua         curl against fixtures http server
tests/unit/test_discovery.lua   canned transport per provider
tests/e2e/test_discovery.lua    child: discover() merges into registry lists
```

## Decisions

- http.lua shells out to curl synchronously via `vim.system(...):wait()`
  for now; the async job queue (epic 5llk) will wrap the same interface
  later. `request` returns `{ status, headers, body }` with headers keys
  lowercased. `-w "\n%{http_code}"` separates status; `-D -` dumps headers.
- Pagination helpers live in discovery.lua per forge since the conventions
  differ (Link header vs page params vs X-Next-Page).
- GitHub owner type: GET `<api>/users/<owner>` once; `type == "Organization"`
  switches to the orgs endpoint.
- Tokens: github tries `gh auth token` (system call, failure ok) then the
  env var from `auth.env`; forgejo/gitlab read `auth.env` only.
- `discover(rules, hip_cfg, http)` is pure with injected http; init wires
  the real one.
- Errors per rule are collected; `discover()` result is
  `{ lists = {...}, errors = {...} }` and init notifies once per error.
