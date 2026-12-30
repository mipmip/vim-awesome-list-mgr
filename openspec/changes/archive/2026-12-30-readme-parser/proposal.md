# Proposal: readme-parser

Epic bean: [.beans/vim-awesome-list-mgr-tx9d--awesome-readme-parser.md](../../../.beans/vim-awesome-list-mgr-tx9d--awesome-readme-parser.md)
Milestone: 03 Cloning and index (vim-awesome-list-mgr-45lw)

## What

`lua/awesome/core/parser.lua` turns an awesome-list README into a tree:

- title from the first H1, fallback to a given default
- sections from `#`..`######` headings with level, line and parent (nearest
  shallower heading); the "Contents"/"Table of Contents" section is skipped
- entries from `- [Name](url) - Desc.` and `* [Name](url) — Desc.`
  bullets, optional description, nested bullets belong to the same section
- fenced code blocks and HTML comments are ignored
- line numbers are 1-based and point at the entry/heading line

## Why

The index, panel and search are all built on this structure.

## Out of scope

Index storage/refresh (epic vim-awesome-list-mgr-hsx3), editing.
