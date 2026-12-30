# Design: hip-clone-paths

## Files

```
lua/awesome/core/yaml.lua       line-based recursive parser
lua/awesome/core/template.lua   {{.Field}} renderer
lua/awesome/core/repo_ref.lua   ref parse/format
lua/awesome/core/hip.lua        config discovery + resolve()
lua/awesome/init.lua            M.hip() accessor (cached)
tests/unit/test_yaml.lua
tests/unit/test_template.lua
tests/unit/test_repo_ref.lua
tests/unit/test_hip.lua         incl. tests/fixtures/hip-config.example.yaml
tests/e2e/test_hip.lua          child nvim with fixture env
tests/fixtures/hip-config.example.yaml   copy of hip's example
```

## Decisions

- yaml.lua is line-based with an indentation stack. It supports exactly the
  constructs in hip's config.example.yaml plus registry.yaml: comments,
  `key: value`, `key:` (nested block), `- scalar`, `- key: value` (mapping
  in sequence, continuation keys at deeper indent), flow `[a, b]`,
  quoted scalars, booleans, null, integers. Tabs for indentation are an
  error. Duplicate keys are an error. This is a reader, not a general
  YAML parser; anything else errors with the line number.
- template.lua only supports `{{.Field}}` with the nine clonepath fields
  (plus lowercase placeholders `{short}` etc. handled by hip.lua for the
  URL template via a separate simple gsub). Any other `{{` usage errors.
- repo_ref format: `^([%a%d]+):([%w_.-]+)/([%w_.-]+)$`.
- glob matching for vcs_rules: translate `*` -> `.*`, `?` -> `.`, anchor
  both ends, case-sensitive (path.Match semantics).
- host is derived from provider `web_url` by stripping the scheme.
- hip.lua `resolve(ref, opts)` returns
  `{ ref = {...}, provider = ..., path = ..., url = ..., vcs = "git"|"jj" }`.
  `opts.clone_url_template` comes from setup config.
- Errors all carry the `awesome: ` prefix via util.error.
- init.lua gains `M.hip()` which loads and caches the hip config using the
  effective setup config; `M.reload()` clears the cache (used by tests).
