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

# Directory word check: the portal matches words in every text file of the plugin, README and
# plugin.json included. See docs/directory-review.md. Keep these rules at least as strict.
words() { # $1 label, $2 regex (grep -E, case-insensitive)
  hits=$(grep -rnIiE "$2" $D --include='*.md' --include='*.json' --include='*.txt' --include='*.yml' --include='*.yaml' || true)
  [ -z "$hits" ] && ok "directory words: $1" || { bad "directory words: $1"; printf '%s\n' "$hits" | sed 's/^/     /'; }
}
words "install steps"            '\binstall'
words "package managers"         '\b(npm|npx|pnpm|yarn|bunx?|pipx?|pip3|uvx?|brew|apt(-get)?|cargo|composer|gem)\b'
words "shell and download"       '\b(curl|wget|git|sudo|bash|zsh|sh|chmod|ssh|scp|rsync|gitleaks)\b|```(sh|bash|shell|console)'
words "variables"                '\$\{?[A-Za-z_][A-Za-z0-9_.]*'
words "command options"          '(^|[[:space:]`(])--[A-Za-z]'
words "settings and credentials" '\.mcp\.json|settings(\.local)?\.json|\.env\b|credential|\.pem\b|\.npmrc|id_rsa|\.claude/|~/\.'
words "agent files"              '\b(CLAUDE|AGENTS)(\.local)?\.md\b'
words "hooks"                    '\bhooks?\b|SessionStart|SessionEnd|PreToolUse|PostToolUse|UserPromptSubmit|SubagentStop|PreCompact'
words "agents"                   '\bagents?\b|\bsubagents?\b|\bclaude (-p|plugin|mcp)\b'
words "character codes"          '&#[0-9]+;|&#x[0-9a-f]+;'
words "address-like code"        '\bwindow\.(top|parent|opener|location)\b|\bdocument\.(cookie|domain)\b'
words "link targets"             '\]\([^)]*[[:space:]][^)]*\)'

big=$(find . -path ./.git -prune -o -type f -size +256k -print); [ -z "$big" ] && ok "file sizes" || bad "files over 256 KiB: $big"
if grep -rIl $'—' --include='*.md' . | grep -v '^./.git/' | grep -q .; then bad "em dashes"; else ok "style"; fi
if command -v gitleaks >/dev/null 2>&1; then gitleaks dir --no-banner -l error . >/dev/null 2>&1 && ok "gitleaks" || bad "gitleaks"; fi
exit $fail
