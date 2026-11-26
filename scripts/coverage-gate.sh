#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."

REPORT="luacov.report.out"
OVERALL_MIN="${OVERALL_MIN:-70}"
CORE_MIN="${CORE_MIN:-80}"

if [[ ! -s "$REPORT" ]]; then
  echo "coverage: $REPORT missing; run scripts/test.sh --coverage" >&2
  exit 1
fi

awk -v omin="$OVERALL_MIN" -v cmin="$CORE_MIN" '
  /^Summary$/ { in_summary = 1; next }
  in_summary && $NF ~ /%$/ && $1 != "Total" && $1 != "File" {
    hits = $(NF - 2); missed = $(NF - 1)
    th += hits; tm += missed; files++
    if ($1 ~ /^lua\/awesome\/core\//) { ch += hits; cm += missed; cfiles++ }
  }
  END {
    if (files == 0) { print "coverage: no files in report"; exit 1 }
    overall = (th + tm) ? 100 * th / (th + tm) : 0
    core = (ch + cm) ? 100 * ch / (ch + cm) : 0
    printf "coverage: overall %.1f%% (min %d%%), core %.1f%% (min %d%%, %d files)\n", overall, omin, core, cmin, cfiles
    if (cfiles == 0) { print "coverage: no lua/awesome/core files"; exit 1 }
    if (overall < omin || core < cmin) exit 1
  }
' "$REPORT"
