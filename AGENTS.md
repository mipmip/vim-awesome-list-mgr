# vim-awesome-list-mgr (awesome.nvim)

A Neovim plugin, in pure Lua, to manage all of Pim's awesome-list
repositories. A central registry repo (`gh:mipmip/awesome-registry`) says
which lists exist. A cached index feeds a side panel (list > section >
entry) and a fuzzy search. Picking a result switches to the list in its own
tab. Lists are cloned automatically at the location hip
(`~/gh.mipmip/hip`) assigns them. Entries can be edited, linted,
link-checked, committed and pushed from the panel.

The full design is in [BRIEFING.md](./BRIEFING.md). Read it before you
start any epic.

## Commands

```bash
nix develop                    # dev shell, isolated XDG dirs in .dev/
nvim                           # dev editor with the plugin from $PWD
scripts/test.sh                # all mini.test suites
scripts/test.sh --coverage     # same, plus luacov report
scripts/coverage-gate.sh       # >= 70% overall, >= 80% lua/awesome/core/
nix flake check                # the ship gate: package, format, tests, coverage
nix run                        # dev editor without entering the shell
stylua lua tests plugin        # format
beans list --ready             # next epics
scripts/ship-change.sh <change> "<subject>"   # gate, archive, commit, push
```

## How to build this project

Work milestone by milestone, in number order. Inside a milestone, take
epics in the order `beans list --ready` gives (respect `blocked-by`).

For each epic:

1. Set the epic bean to `in-progress`.
2. Create one OpenSpec change for it (`/opsx:propose`). Link the bean in
   proposal.md. Specs must have scenarios that the tests can prove.
3. Implement with `/opsx:apply`. Every task that adds behaviour adds tests.
   User-visible behaviour also gets an e2e case in `tests/e2e/`.
4. Ship with `/mip:ship`: this runs `nix flake check`, archives the
   change, commits with jj and pushes `main`. Commit after every archive;
   never archive without committing.
5. Put `openspec-link` in the bean frontmatter and set it to `completed`.
6. When every epic of a milestone is completed, set the milestone to
   `completed` in the same way.

If an epic turns out too large for one change, split it into several
changes, each shipped on its own. Do not create new beans for that.

## Rules

- Commits are authored by Pim Snel alone. No `Co-authored-by`, no
  "Generated with" lines, no other attribution to Claude or Anthropic.
- No comments in code, unless an OpenSpec document, a bean or this file
  requires one.
- Neovim >= 0.10 only. No runtime plugin dependencies.
- `lua/awesome/core/` holds pure logic and never calls UI APIs.
- Tests never touch the network or the real `$HOME`. Use the fixtures in
  `tests/helpers/`.
- Use straight quotes and no em or en dashes in prose.
- Add user-facing changes to `CHANGELOG.md` under `## [Unreleased]`.

## Beans

When I refer to issues like vim-awesome-list-mgr-rn3b checkout the task
in @.beans/vim-awesome-list-mgr-rn3b-*.md

In this project we will use these tasks as epics for making openspec proposals.

WHEN you create a proposal at a link to this task in the proposal.md.
WHEN a bean is used to create an proposal change the status to "in-progress"
WHEN a proposal is archived add the link to the archived proposal in the frontmatter of this task like this:

```
openspec-link: openspec/changes/archive/....
```

You are allowed to update these statuses in the task frontmatter:

- in-progress
- todo
- draft
- completed
- scrapped

When making changes you are allowed to update the date/time in `updated_at` in the task frontmatter

Besides updating status and openspec-link, you are NOT ALLOWED to modify the contents of the task file.
