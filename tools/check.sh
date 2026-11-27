#!/usr/bin/env bash
# Checks for the cto-ops plugin. Exit 1 on any failure.
set -uo pipefail
cd "$(dirname "$0")/.."
fail=0
python3 - <<'PY' || fail=1
import json, sys
p = json.load(open('.claude-plugin/plugin.json')); m = json.load(open('.claude-plugin/marketplace.json'))
v = {x['name']: x['version'] for x in m['plugins']}
if v.get(p['name']) != p['version']:
    print('FAIL version mismatch', p['version'], v); sys.exit(1)
if not p.get('license'):
    print('FAIL no license field'); sys.exit(1)
print('ok   manifests', p['version'])
PY
if command -v claude >/dev/null 2>&1; then
  claude plugin validate . >/dev/null 2>&1 && echo "ok   plugin validate" || { claude plugin validate .; fail=1; }
fi
bash evals/guard_test.sh >/dev/null && echo "ok   guard tests" || { bash evals/guard_test.sh | grep FAIL; fail=1; }
big=$(find . -path ./.git -prune -o -type f -size +256k -print); [ -z "$big" ] && echo "ok   file sizes" || { echo "FAIL files over 256 KiB: $big"; fail=1; }
n=$(find . -path ./.git -prune -o -type f -print | wc -l | tr -d ' '); [ "$n" -le 512 ] && echo "ok   $n files" || { echo "FAIL $n files (max 512)"; fail=1; }
if grep -rIl $'—' --include='*.md' . | grep -v '^./.git/' | grep -q .; then echo "FAIL em dashes"; fail=1; else echo "ok   style"; fi
if command -v gitleaks >/dev/null 2>&1; then gitleaks dir --no-banner -l error . >/dev/null 2>&1 && echo "ok   gitleaks" || { echo "FAIL gitleaks"; fail=1; }; fi
exit $fail
