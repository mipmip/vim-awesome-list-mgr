# Design: registry-schema

## Files

```
lua/awesome/core/registry.lua     validate, merge, ensure_cloned, load
lua/awesome/init.lua             M.registry() accessor (cached, M.reload clears)
examples/awesome-registry/registry.yaml
tests/unit/test_registry.lua
tests/e2e/test_registry.lua
```

## Decisions

- Validation walks known keys only; any other key errors with its dotted
  path (same style as config validation).
- `ensure_cloned` uses synchronous `vim.fn.system` git for now (this epic);
  epic 5llk replaces it with the async `core/vcs.lua` and this function
  delegates to it. Dirty check: `git status --porcelain` empty.
- Registry path comes from `hip.resolve(registry)`; clone URL honors
  `clone_url_template` so tests use `file://` remotes.
- `M.registry()` caches; `M.reload()` clears the cache (used by tests).
- Errors carry the `awesome: ` prefix.
