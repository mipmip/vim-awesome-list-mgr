# parser Specification

## Purpose

TBD - created by archiving change readme-parser. Update Purpose after archive.

## Requirements

### Requirement: parse structure

`parser.parse(text, default_title)` SHALL return
`{ title = ..., sections = { { title, level, line, parent, entries = { { name, url, desc, line } } } } }`
where `parent` is the index of the parent section or nil.

#### Scenario: fixture README

- GIVEN `fixtures.default_readme`
- WHEN parsed
- THEN title is "Awesome Fixture", there are 3 sections (Tools, Libraries,
  Resources), the Contents section is absent, Libraries contains the nested
  bullet, and the entry inside the fenced code block is not parsed

#### Scenario: entry variants

- GIVEN bullets `- [A](https://a) - Desc.` and `* [B](https://b) — Other.`
  and `- [C](https://c)`
- WHEN parsed
- THEN three entries with name, url and desc ("Other." for the em dash
  variant, "" for the one without description)

#### Scenario: heading levels and parents

- GIVEN `# T`, `## A`, `### A1`, `## B`
- WHEN parsed
- THEN sections are T, A, A1, B and A1.parent is the index of A

#### Scenario: code blocks and comments ignored

- GIVEN a fenced block containing `- [X](u) - d` and `<!-- - [Y](u) - d -->`
- WHEN parsed
- THEN neither X nor Y appears

#### Scenario: title fallback

- GIVEN a README without H1
- WHEN parsed with default_title "awesome-x"
- THEN title is "awesome-x"

### Requirement: performance

Parsing a 5000-entry README SHALL take under 100 ms.

#### Scenario: large input

- GIVEN a generated README with 5000 entries
- WHEN parsed and the wall time measured
- THEN it is below 100 ms
