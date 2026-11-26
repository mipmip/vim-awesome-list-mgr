#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."

: "${MINI_PATH:?MINI_PATH is not set; run inside nix develop}"

if [[ "${1:-}" == "--coverage" ]]; then
  export AWESOME_COVERAGE=1
  rm -f luacov.stats.out luacov.report.out
fi

shopt -s nullglob
files=(tests/unit/test_*.lua tests/e2e/test_*.lua)
if ((${#files[@]} == 0)); then
  echo "test: no tests found in tests/unit or tests/e2e" >&2
  exit 1
fi

nvim --headless --noplugin -u tests/minimal_init.lua \
  -c "lua MiniTest.run({ execute = { reporter = MiniTest.gen_reporter.stdout({ group_depth = 2 }) } })"

if [[ "${AWESOME_COVERAGE:-}" == "1" ]]; then
  sed -i "s#:$PWD/#:#" luacov.stats.out
  luacov
fi
