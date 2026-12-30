# vcs Specification

## Purpose

TBD - created by archiving change async-vcs-jobs. Update Purpose after archive.

## Requirements

### Requirement: job queue

`core/jobs.lua` SHALL run commands with at most `max_jobs` concurrent
`vim.system` processes. Callbacks SHALL run on the main loop via
`vim.schedule`. `jobs.wait_all(timeout_ms)` SHALL block until the queue is
empty or the timeout. A module `transport` (table with `spawn`) SHALL
replace real processes in unit tests.

#### Scenario: concurrency bound

- GIVEN max_jobs = 2 and 5 jobs that each sleep 100ms (faked transport records start/end times)
- WHEN all are queued
- THEN at no time more than 2 overlap

#### Scenario: callbacks on main loop

- GIVEN a finished job
- WHEN on_done fires
- THEN it runs inside `vim.schedule` (checked with a fast event flag)

### Requirement: clone

`vcs.clone(resolved, cb?)` SHALL create parent dirs and run the VCS-correct
clone command; with a callback it SHALL go through the job queue, without
it SHALL block and return the result table `{ code, stdout, stderr }`.

#### Scenario: git and jj clone from file remote

- GIVEN a bare remote built by fixtures and resolved = { path, url, vcs }
- WHEN cloned with vcs "git"
- THEN `<path>/.git` exists and `git -C <path> log` shows the fixture commit
- WHEN cloned with vcs "jj"
- THEN `<path>/.jj` and `<path>/.git` both exist (colocated)

### Requirement: status

`vcs.status(path)` SHALL return one of `not_cloned`, `clean`, `dirty`,
`ahead`. VCS detection for an existing clone SHALL use `.jj` presence.

#### Scenario: status transitions

- GIVEN a fresh git clone
- THEN status is clean
- WHEN a file is modified
- THEN status is dirty
- WHEN a commit is made without push and an upstream exists
- THEN status is ahead

### Requirement: pull only when clean

`vcs.pull(resolved, cb?)` SHALL skip the pull when status is dirty and
SHALL fast-forward otherwise (git) or fetch+rebase onto trunk (jj).

#### Scenario: dirty clone is not pulled

- GIVEN a clone with an uncommitted change and a remote with a new commit
- WHEN pull runs
- THEN the working copy is unchanged and no error is raised

#### Scenario: clean clone is fast-forwarded

- GIVEN a clean clone and a remote with a new commit
- WHEN pull runs
- THEN `git -C <path> log` contains the new commit

### Requirement: commit and push

`vcs.commit(path, msg, cb?)` and `vcs.push(path, cb?)` SHALL use git or jj
per the clone's detected VCS. jj push SHALL set the default-branch bookmark
to `@-` first.

#### Scenario: commit and push to bare remote

- GIVEN a git clone of a fixture remote
- WHEN a file is changed, committed with message "x", and pushed
- THEN `git -C <bare> log main` contains "x"
- GIVEN a jj colocated clone
- WHEN committed and pushed the same way
- THEN the bare remote's main contains the commit and the clone has no error
