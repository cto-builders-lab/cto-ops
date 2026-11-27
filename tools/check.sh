#!/usr/bin/env bash
# Checks for this repo. Exit 1 on any failure.
set -uo pipefail
cd "$(dirname "$0")/.."
fail=0
ok(){ printf 'ok   %s\n' "$1"; }; bad(){ printf 'FAIL %s\n' "$1"; fail=1; }

python3 - <<'PY' || fail=1
import json, sys
m = json.load(open('.claude-plugin/marketplace.json')); bad = 0
for e in m['plugins']:
    p = json.load(open(e['source'] + '/.claude-plugin/plugin.json'))
    if p['version'] != e['version'] or not p.get('license'):
        print('FAIL manifest', e['name']); bad = 1
    else:
        print('ok   manifest', e['name'], p['version'])
sys.exit(bad)
PY

if command -v claude >/dev/null 2>&1; then
  for d in . plugins/cto-ops plugins/cto-guard; do
    claude plugin validate "$d" >/dev/null 2>&1 && ok "validate $d" || { claude plugin validate "$d"; fail=1; }
  done
fi

bash plugins/cto-guard/evals/guard_test.sh >/dev/null && ok "guard tests" || { bash plugins/cto-guard/evals/guard_test.sh | grep FAIL; fail=1; }

# Directory rules for plugins/cto-ops (submitted to the plugin directory)
D=plugins/cto-ops
other=$(find $D -type f ! -name '*.md' ! -name '*.json' ! -name '*.yaml' ! -name '*.yml' ! -name '*.txt' ! -name '*.png' ! -name 'LICENSE' ! -name '.gitignore')
[ -z "$other" ] && ok "directory: file types" || bad "directory: file types not allowed: $other"
shebang=$(grep -rlI '^#!' $D || true); [ -z "$shebang" ] && ok "directory: no #! files" || bad "directory: #! in $shebang"
[ ! -e $D/hooks ] && ! grep -rqs '"hooks"' $D/.claude-plugin && ok "directory: no hooks" || bad "directory: hooks present"
at=$(grep -rhE '^allowed-tools:' $D/skills | grep -vE '^allowed-tools:\s*((Read|Grep|Glob|LS)(,\s*)?)+\s*$' || true)
[ -z "$at" ] && ok "directory: allowed-tools" || bad "directory: allowed-tools beyond Read/Grep/Glob/LS: $at"
grep -rqiE 'curl[^|]*\|\s*(ba)?sh|wget[^|]*\|\s*(ba)?sh' $D && bad "directory: download-and-run pattern" || ok "directory: no download-and-run"
grep -rqE '\b(CLAUDE|AGENTS)(\.local)?\.md$' <(find $D -type f) && bad "directory: CLAUDE.md or AGENTS.md" || ok "directory: no CLAUDE.md"
[ -f $D/.claude-plugin/icon.png ] && ok "directory: icon" || bad "directory: no icon"

big=$(find . -path ./.git -prune -o -type f -size +256k -print); [ -z "$big" ] && ok "file sizes" || bad "files over 256 KiB: $big"
if grep -rIl $'—' --include='*.md' . | grep -v '^./.git/' | grep -q .; then bad "em dashes"; else ok "style"; fi
if command -v gitleaks >/dev/null 2>&1; then gitleaks dir --no-banner -l error . >/dev/null 2>&1 && ok "gitleaks" || bad "gitleaks"; fi
exit $fail
