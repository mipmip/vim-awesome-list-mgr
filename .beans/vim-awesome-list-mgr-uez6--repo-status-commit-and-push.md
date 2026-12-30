---
# vim-awesome-list-mgr-uez6
title: Repo status, commit and push
status: completed
openspec-link: openspec/changes/archive/2026-12-30-repo-actions/proposal.md
type: epic
created_at: 2026-11-26T23:30:22Z
updated_at: 2026-11-26T23:30:22Z
parent: vim-awesome-list-mgr-qo53
---

## Goal
Version control of lists from the panel (BRIEFING.md section 10).

## Acceptance
- panel status markers come from core/vcs.lua status, refreshed after writes and on focus
- c commits the current list with a prompted message (jj commit / git commit -am)
- p pushes (jj: bookmark of @- set to the default branch, then jj git push; git: git push)
- :Awesome status, :Awesome commit, :Awesome push mirror the keys
- failures show the stderr of the command

## Tests
e2e for git and jj fixture lists: edit, commit, push to the bare remote, verify the remote has the commit.
