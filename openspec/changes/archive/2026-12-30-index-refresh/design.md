# Design: index-refresh

## Files

```
lua/awesome/core/index.lua     path, load, save, build_list, flat_items
lua/awesome/core/fuzzy.lua       rank()
lua/awesome/core/refresh.lua    refresh(opts, cb), refresh_if_stale, timer
lua/awesome/init.lua            M.refresh, M.index, timer start on init
lua/awesome/command.lua         register "refresh"
tests/unit/test_index.lua       roundtrip, corrupt, version
tests/unit/test_fuzzy.lua       ranking
tests/e2e/test_index.lua       full refresh against fixtures, stale check, autocmd
```

## Decisions

- Refresh orchestration counts pending clone/pull jobs; when the count
  reaches zero it parses READMEs synchronously (fast, local disk), writes the
  index and fires the autocmd via vim.schedule. cb likewise.
- `refresh_if_stale()` reads the index file's generated_at; the hourly
  uv timer calls it. Timer is created in init() only once.
- Registry refresh_interval overrides the setup default only when the
  setup value is the default "24h".
- Index lists are keyed by repo id; uncloned lists appear with
  cloned=false and empty sections.
- flat_items(index) yields { list_id, list_title, kind, section_path,
  name, url, desc, line, path } for search/panel.
- All notifications prefixed "awesome: ".
