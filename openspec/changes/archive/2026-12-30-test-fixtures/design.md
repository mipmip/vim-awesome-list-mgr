# Design: test-fixtures

## Files

```
tests/helpers/fixtures.lua        all helpers, one module
tests/helpers/http_server.py      status-code server on an ephemeral port
tests/unit/test_fixtures.lua      self-tests proving the fixtures work
```

## fixtures.lua API

```lua
local fixtures = require("helpers.fixtures")

local env = fixtures.make_env()          -- temp root, hip config, remotes dir
fixtures.make_list_remote(env, "awesome-nix", { ["README.md"] = readme })
fixtures.make_registry(env, registry_yaml)
local child = MiniTest.new_child_neovim()
local saved = fixtures.start_child(child, env, { max_jobs = 2 })
fixtures.stop_child(child, saved)
local srv = fixtures.start_http_server()
fixtures.canned({ ... })                  -- transport for core/http tests
env.cleanup()
```

## Decisions

- One temp root per `make_env()`, removed by `cleanup()` with
  `vim.fn.delete(root, "rf")`. Tests call it in `after_each`/`after_all`.
- Repos are built with a work clone (`git init`, `git add`, `git commit`,
  `git push`) into a `--bare` remote, so fixtures exercise real git
  objects. `git -c user.email=... -c user.name=...` on every commit; the
  tests sandbox has no git identity configured.
- Default branch `main`.
- The hip config uses only plain YAML so the future minimal reader handles
  it: block mappings, block sequences, plain and quoted scalars, comments.
- `start_child` sets `vim.env.HOME` / `XDG_*` in the test process before
  `child.restart`, because the child inherits the parent environment and
  computes `stdpath()` at startup. It returns the previous values so
  `stop_child` can restore them. It also sets `GIT_CONFIG_NOSYSTEM=1`
  and `HOME`-relative git identity via `GIT_AUTHOR_*`/`GIT_COMMITTER_*`
  so child-side git works without a global config.
- `clone_url_template` default in fixtures:
  `"file://" .. env.remotes .. "/{repo}.git"`.
- http_server.py uses only the stdlib: `http.server.ThreadingHTTPServer`
  bound to port 0, prints `PORT <n>` on stdout, routes: `/ok` 200,
  `/missing` 404, `/teapot` 418, `/redirect` 302 Location /ok, `/slow`
  sleeps 30s, HEAD mirrors GET without body. `start_http_server` uses
  `vim.fn.jobstart` with `on_stdout` to capture the port, then polls the
  URL with curl until it answers (max 5s).
- `canned()` returns a transport object with `request(method, url, opts)`;
  redirects are followed manually by the caller through
  `opts.follow_redirects` implemented in core/http.lua later, so the
  canned table may map the redirect target too.

## Self-tests

- make_env layout + cleanup removes the root
- list remote is bare, `git show main:README.md` matches, default README
  has 3 sections and 6+ entries
- registry remote has registry.yaml
- start_child: child `stdpath("cache")` under env.home, awesome config
  registry value, env restored after stop_child
- http server: 200/404/418/302 on the documented paths, refuses after stop
- canned transport hit and miss
