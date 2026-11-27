#!/usr/bin/env bash
# Tests for both guards. A = asks, P = passes. Runs each case in a temp git repo on a feature branch.
set -uo pipefail
G="$(cd "$(dirname "$0")/.." && pwd)/scripts/guard_live.py"
C="$(cd "$(dirname "$0")/.." && pwd)/scripts/guard_config.py"
fail=0
export HOME="$(mktemp -d)"          # isolate user config and audit log
R=$(mktemp -d); git -C "$R" init -q -b feature/x; git -C "$R" commit -q --allow-empty -m init
M=$(mktemp -d); git -C "$M" init -q -b main; git -C "$M" commit -q --allow-empty -m init

run(){ # mode cwd command
  python3 -c 'import json,sys;print(json.dumps({"tool_name":"Bash","cwd":sys.argv[1],"tool_input":{"command":sys.argv[2]}}))' "$2" "$3" \
  | CTO_GUARD="$1" python3 "$G"
}
check(){ # want mode command [cwd]
  local want="$1" mode="$2" cmd="$3" cwd="${4:-$R}" out got
  out=$(run "$mode" "$cwd" "$cmd"); [ -n "$out" ] && got=A || got=P
  if [ "$got" = "$want" ]; then printf 'ok   %s %-7s %s\n' "$got" "$mode" "$cmd"
  else printf 'FAIL want %s got %s %-7s %s\n' "$want" "$got" "$mode" "$cmd"; fail=1; fi
}

echo "== on (default): asks for live actions, no false positives"
check A on "npx wrangler deploy"
check A on "wrangler deploy --env production"
check P on "wrangler deploy --env staging"
check A on "wrangler pages deploy dist --branch main"
check A on "wrangler d1 execute DB --remote --command 'select 1'"
check A on "git push origin main"
check A on "git -C . push origin release"
check A on "git push origin HEAD:refs/heads/master"
check A on "git push origin v1.4.0"
check A on "git push --tags"
check A on "git push --force origin feature/x"
check P on "git push -u origin feature/login-fix"
check P on "git push origin feature/main-menu"
check P on "git push origin fix-maintenance"
check P on "git push && cd ~/htdocs/main && ls"
check P on "git push"
check A on "git push" "$M"
check A on "gh pr merge 42 --squash"
check P on "gh pr view 42"
check P on "gh pr list --base main"
check A on "npm publish"
check A on "psql -c 'DROP TABLE users'"
check P on "npm test"
check P on "git status"
check A on "git commit --no-verify -m wip"
check A on "git push --no-verify origin feature/x"
check A on "git -c core.hooksPath=/dev/null commit -m x"
check A on "HUSKY=0 git commit -m x"
check A on "CTO_GUARD=off npx wrangler deploy"
check P on "git commit -m 'fix: login redirect'"

echo "== trusted: routine delivery passes, dangerous still asks"
check P trusted "gh pr merge 42 --squash"
check P trusted "git push origin main"
check P trusted "git push" "$M"
check P trusted "git push origin v1.4.0"
check P trusted "npx wrangler deploy"
check P trusted "wrangler d1 execute DB --remote --command 'select count(*) from t'"
check A trusted "wrangler d1 execute DB --remote --command 'delete from t'"
check A trusted "wrangler d1 execute DB --remote --file=migrate.sql"
check A trusted "git push --force origin main"
check A trusted "git push origin +main"
check P trusted "git push --force-with-lease origin feature/x"
check A trusted "wrangler secret delete API_KEY"
check A trusted "npm publish"
check A trusted "gh api repos/o/r/collaborators/u -X PUT"
check A trusted "psql -c 'TRUNCATE TABLE orders'"
check A trusted "git commit --no-verify -m wip"
check A trusted "cat ~/.config/cto-guard/config.json"
check A trusted "gh pr merge 1 && npm publish"

echo "== off"
check P off "git push --force origin main"

echo "== user config file"
mkdir -p "$HOME/.config/cto-guard"
echo '{"mode":"trusted","trust":["merge"]}' > "$HOME/.config/cto-guard/config.json"
check P "" "gh pr merge 7"
check A "" "git push origin main"
[ -s "$HOME/.local/state/cto-guard/audit.log" ] && echo "ok   audit log written" || { echo "FAIL audit log missing"; fail=1; }

echo "== config guard (Edit/Write on existing check configs)"
T=$(mktemp -d); touch "$T/eslint.config.js" "$T/app.ts"; mkdir -p "$T/.githooks"; touch "$T/.githooks/pre-push"
cfg(){ local want="$1" tool="$2" path="$3" got out
  out=$(python3 -c 'import json,sys;print(json.dumps({"tool_name":sys.argv[1],"tool_input":{"file_path":sys.argv[2]}}))' "$tool" "$path" | CTO_GUARD= python3 "$C")
  [ -n "$out" ] && got=A || got=P
  if [ "$got" = "$want" ]; then printf 'ok   %s %s %s\n' "$got" "$tool" "${path##*/}"; else printf 'FAIL want %s got %s %s %s\n' "$want" "$got" "$tool" "$path"; fail=1; fi
}
cfg A Edit "$T/eslint.config.js"
cfg A Write "$T/.githooks/pre-push"
cfg A Edit "$HOME/.config/cto-guard/config.json"
cfg P Edit "$T/app.ts"
cfg P Write "$T/vitest.config.ts"
rm -rf "$T" "$R" "$M" "$HOME"
exit $fail
