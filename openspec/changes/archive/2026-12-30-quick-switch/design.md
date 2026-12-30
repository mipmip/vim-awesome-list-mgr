# Design: quick-switch

`switch(id, line?)`:

1. resolve the list via `require("awesome").resolve(id)` (hip path/url/vcs)
2. if not cloned, clone synchronously via the job queue (wait) when invoked
   from a command; async callers get a notification
3. find an existing tabpage whose `tcd` equals the clone path; if found,
   switch to it, else `:tabnew`, `:tcd` into the clone, edit the README
4. if `line` is given, move the cursor to it

`require("awesome").switch` wraps it; `:Awesome switch <id>` completes ids
from the index.
