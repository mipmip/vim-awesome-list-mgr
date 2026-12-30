# Design: readme-parser

## Files

```
lua/awesome/core/parser.lua      parse(text, default_title)
tests/unit/test_parser.lua       structure, variants, nesting, code blocks, perf
```

## Decisions

- Single pass over lines with a small state machine: in_fence toggling on
  ``` fences, skip lines inside HTML comments (`<!--` ... `-->`).
- Heading: `^(#+)%s+(.-)%s*#*$`. Entry: `^%s*[-*]%s+%[([^%]]+)%]%(([^)]+)%)%s*[-—]%s*(.*)$`
  with the separator being " - " or " — " (em dash), description optional;
  also accept entries without separator but with a link.
- Nested bullets (deeper indent) attach to the current section, not a new one.
- TOC detection: section title matching `^contents$` or `^table of contents$`
  (case-insensitive) is skipped together with its entries.
- parent links computed after the pass with a stack of (level -> section index).
- Pure string processing; no I/O.
