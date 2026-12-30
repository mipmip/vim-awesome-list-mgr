#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."

: "${MINI_PATH:?MINI_PATH is not set; run inside nix develop}"

if [[ "${1:-}" == "--coverage" ]]; then
  export AWESOME_COVERAGE=1
  rm -f luacov.stats.out luacov.report.out
fi

export GIT_ALLOW_PROTOCOL=file GIT_TERMINAL_PROMPT=0 GIT_ASKPASS=false SSH_ASKPASS_REQUIRE=never
export JJ_USER=Test JJ_EMAIL=test@example.com
shopt -s nullglob
files=(tests/unit/test_*.lua tests/e2e/test_*.lua)
if ((${#files[@]} == 0)); then
  echo "test: no tests found in tests/unit or tests/e2e" >&2
  exit 1
fi

nvim --headless --noplugin -u tests/minimal_init.lua \
  -c "lua local ok, err = pcall(MiniTest.run, { execute = { reporter = MiniTest.gen_reporter.stdout({ group_depth = 2 }) } }) if not ok then print(err) vim.cmd('cquit 1') end"

if [[ "${AWESOME_COVERAGE:-}" == "1" ]]; then
  sed -i "s#:$PWD/#:#" luacov.stats.out
  luacov
fi
