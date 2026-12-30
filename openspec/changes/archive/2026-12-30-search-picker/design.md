# Design: search-picker

Single floating window, one buffer: line 1 is the prompt (`> query`, insert
mode), the lines below are the ranked results (kind icon, list, section,
entry, desc). On every `TextChangedI` the query is re-ranked over
`index.flat_items` with `fuzzy.rank_pos` (limit 100) and the results are
rewritten; matched positions become extmarks with `AwesomePickerMatch`.
`<CR>` selects the highlighted result, `<Esc>`/`q` closes. Empty index shows
a hint line. Results update synchronously per keystroke; ranking is C-side
(`vim.fn.matchfuzzypos`), measured with 20k items in a unit test.
