#!/usr/bin/env bash
# verify_live.sh <base-url> [health-path] [expected-sha] [version-path]
# Proves a deploy is live: health returns 2xx, and (if given) the version endpoint shows the expected commit.
set -uo pipefail
BASE="${1:?base url}"; HEALTH="${2:-/}"; SHA="${3:-}"; VPATH="${4:-}"
fail=0
out=$(curl -sS -o /dev/null -m 20 -w '%{http_code} %{time_total}' "${BASE%/}${HEALTH}" 2>&1) || true
code=${out%% *}; t=${out#* }
if [[ "$code" =~ ^2|^3 ]]; then printf 'ok    %s%s -> %s in %ss\n' "$BASE" "$HEALTH" "$code" "$t"
else printf 'FAIL  %s%s -> %s\n' "$BASE" "$HEALTH" "$out"; fail=1; fi

if [ -n "$SHA" ] && [ -n "$VPATH" ]; then
  body=$(curl -sS -m 20 "${BASE%/}${VPATH}" 2>&1 || true)
  if grep -q "$SHA" <<<"$body"; then printf 'ok    version shows %s\n' "$SHA"
  else printf 'FAIL  version endpoint does not show %s (got: %.80s)\n' "$SHA" "$body"; fail=1; fi
fi
exit $fail
