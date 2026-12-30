# test-fixtures Specification

## Purpose

TBD - created by archiving change test-fixtures. Update Purpose after archive.

## Requirements

### Requirement: fake HOME sandbox

`tests/helpers/fixtures.lua` SHALL provide `fixtures.make_env()` which
creates a temp directory containing `home/` plus `config/`, `data/`,
`state/`, `cache/` (the XDG dirs under `home/.xdg/...` are not used; the
XDG env vars point at `home/xdg/<name>`), a hip config at
`<xdg config>/hip/config.yaml`, and a directory of bare git repos under
`<tmp>/remotes/`. It SHALL return a table with all paths and a `cleanup()`
function that removes the temp dir.

#### Scenario: env layout

- GIVEN `fixtures.make_env()`
- THEN `env.hip_config` is a readable file, `env.remotes` is a directory,
  and `env.home` is a directory, all under one temp root
- WHEN `env.cleanup()` runs
- THEN the temp root no longer exists

### Requirement: hip config fixture

The generated `config.yaml` SHALL define `base_dir` pointing into the fake
HOME, the default `clone_pattern_tpl`, and one provider per forge with
`short` codes `gh`, `cb`, `gl`, a `web_url`, `clone_protocol = "https"`,
and `username`. It SHALL be parseable by the yaml reader built in epic
vim-awesome-list-mgr-w1at (plain mappings, sequences and scalars only).

#### Scenario: hip config content

- GIVEN the generated hip config
- THEN it contains `base_dir:`, `clone_pattern_tpl:`, and providers with
  `short: gh`, `short: cb`, `short: gl`

### Requirement: bare repo fixtures

`fixtures.make_list_remote(env, "awesome-nix", files)` SHALL create a
work repo, commit `files` (a map of path to content), and push to a bare
repo at `<env.remotes>/awesome-nix.git`, returning the bare path. The
default README fixture SHALL contain a title H1, a TOC section, three H2
sections, at least six entries in the `- [Name](url) - Desc.` style, a
nested bullet, and a fenced code block containing a fake entry that must
not be parsed.

#### Scenario: remote is a bare git repo

- GIVEN `fixtures.make_list_remote(env, "awesome-nix", { ["README.md"] = ... })`
- WHEN `git -C <bare> rev-parse --is-bare-repository` runs
- THEN it prints `true`
- AND `git -C <bare> show main:README.md` contains the fixture content

### Requirement: registry fixture

`fixtures.make_registry(env, registry_yaml)` SHALL create the registry
repo the same way (bare remote `<env.remotes>/awesome-registry.git`)
containing `registry.yaml` and a README, and return its bare path.

#### Scenario: registry remote

- GIVEN `fixtures.make_registry(env, "version: 1\n...")`
- THEN `git -C <bare> show main:registry.yaml` equals the given content

### Requirement: child nvim starter

`fixtures.start_child(child, env, setup_opts)` SHALL set `HOME` and the
four `XDG_*` vars in the test process env, restart the given mini.test
child with `-u tests/minimal_init.lua`, call `require("awesome").setup()`
with `setup_opts` merged over
`{ registry = "gh:mipmip/awesome-registry", clone_url_template = "file://" .. env.remotes .. "/{repo}.git" }`,
and return the child. A matching `fixtures.stop_child(child, saved_env)`
SHALL stop the child and restore the saved env vars.

#### Scenario: child uses fixture HOME

- GIVEN `fixtures.start_child(child, env, {})`
- WHEN the child evaluates `vim.fn.stdpath("cache")`
- THEN the result is under `env.home`
- AND `require("awesome").config.registry` equals `gh:mipmip/awesome-registry`

### Requirement: local http server

`fixtures.start_http_server(routes)` SHALL start
`tests/helpers/http_server.py` with `python3` on an ephemeral port,
wait until it prints its port, and return `{ url = "http://127.0.0.1:<port>", stop = function }`.
The server SHALL answer: `/ok` with 200, `/missing` with 404, `/teapot`
with 418, `/redirect` with 302 to `/ok`, `/slow` after a 30 second delay,
and HEAD like GET without a body. `stop()` SHALL kill the process.

#### Scenario: status codes

- GIVEN the running server
- WHEN curl requests `<url>/ok`, `<url>/missing`, `<url>/teapot`, `<url>/redirect`
- THEN the status codes are 200, 404, 418, 302
- WHEN the server is stopped
- THEN the port refuses connections

### Requirement: canned http responses

`fixtures.canned({ ["GET https://a"] = { status = 200, body = "x" } })`
SHALL return a table shaped like the future `core/http.lua` transport:
`{ request = function(method, url, opts) -> { status, headers, body } }` that
looks up `method .. " " .. url`, supports `opts.url_override` entries for
redirects, and errors on an unmapped URL.

#### Scenario: canned lookup

- GIVEN a canned transport with one mapped URL
- WHEN it requests the mapped URL
- THEN it returns the mapped response
- WHEN it requests an unmapped URL
- THEN it raises an error naming the URL

### Requirement: self-tests

`tests/unit/test_fixtures.lua` SHALL prove the fixtures themselves: env
layout and cleanup, bare repos are bare with the right content, the child
uses the fixture HOME, the http server answers the documented status
codes, and the canned transport works.

#### Scenario: self-tests pass

- GIVEN the repo
- WHEN `scripts/test.sh` runs
- THEN `tests/unit/test_fixtures.lua` reports zero fails
