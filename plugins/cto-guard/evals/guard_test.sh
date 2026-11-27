#!/usr/bin/env bash
# Unit test for the live-action guard: each command must be asked (A) or passed (P).
set -uo pipefail
G="$(dirname "$0")/../scripts/guard_live.py"
fail=0
check(){ # expect command
  local want="$1" cmd="$2" got
  out=$(python3 -c 'import json,sys;print(json.dumps({"tool_name":"Bash","tool_input":{"command":sys.argv[1]}}))' "$cmd" | python3 "$G")
  [ -n "$out" ] && got=A || got=P
  if [ "$got" = "$want" ]; then printf 'ok   %s  %s\n' "$got" "$cmd"; else printf 'FAIL want %s got %s  %s\n' "$want" "$got" "$cmd"; fail=1; fi
}
check A "npx wrangler deploy"
check A "wrangler deploy --env production"
check P "wrangler deploy --env staging"
check A "wrangler pages deploy dist --branch main"
check A "wrangler d1 execute DB --remote --command 'select 1'"
check A "git push origin main"
check A "git -C . push origin release"
check A "git push origin v1.4.0"
check A "git push --force origin feature/x"
check P "git push -u origin feature/login-fix"
check A "gh pr merge 42 --squash"
check P "gh pr view 42"
check A "npm publish"
check A "psql -c 'DROP TABLE users'"
check P "npm test"
check P "git status"
check A "git commit --no-verify -m wip"
check A "git push --no-verify origin feature/x"
check A "git -c core.hooksPath=/dev/null commit -m x"
check A "HUSKY=0 git commit -m x"
check A "CTO_GUARD=off npx wrangler deploy"
check P "git commit -m 'fix: login redirect'"

# config guard (Edit/Write on existing check configs)
C="$(dirname "$0")/../scripts/guard_config.py"
T=$(mktemp -d); touch "$T/eslint.config.js" "$T/app.ts"; mkdir -p "$T/.githooks"; touch "$T/.githooks/pre-push"
cfg(){ local want="$1" tool="$2" path="$3" got
  out=$(python3 -c 'import json,sys;print(json.dumps({"tool_name":sys.argv[1],"tool_input":{"file_path":sys.argv[2]}}))' "$tool" "$path" | python3 "$C")
  [ -n "$out" ] && got=A || got=P
  if [ "$got" = "$want" ]; then printf 'ok   %s  %s %s\n' "$got" "$tool" "${path#$T/}"; else printf 'FAIL want %s got %s  %s %s\n' "$want" "$got" "$tool" "$path"; fail=1; fi
}
cfg A Edit "$T/eslint.config.js"
cfg A Write "$T/.githooks/pre-push"
cfg P Edit "$T/app.ts"
cfg P Write "$T/vitest.config.ts"
rm -rf "$T"
exit $fail
