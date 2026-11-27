#!/usr/bin/env bash
# preflight.sh <staging|production> [deploy-file]
# Checks the repo is fit to deploy. Prints one line per check and exits 1 if any check fails.
set -uo pipefail
ENV="${1:-staging}"
FILE="${2:-devops/DEPLOY.md}"
fail=0
ok()  { printf 'ok    %s\n' "$1"; }
bad() { printf 'FAIL  %s\n' "$1"; fail=1; }
warn(){ printf 'warn  %s\n' "$1"; }

git rev-parse --is-inside-work-tree >/dev/null 2>&1 || { bad "not a git repo"; exit 1; }
[ -f "$FILE" ] && ok "deploy contract $FILE" || bad "no deploy contract at $FILE (copy templates/DEPLOY.md from the cto-ops plugin)"

[ -z "$(git status --porcelain)" ] && ok "working tree clean" || bad "uncommitted changes"

branch=$(git rev-parse --abbrev-ref HEAD)
sha=$(git rev-parse --short HEAD)
ok "branch $branch at $sha"

git fetch --quiet origin 2>/dev/null || warn "could not fetch origin"
if git rev-parse --verify --quiet "@{u}" >/dev/null; then
  read -r behind ahead < <(git rev-list --left-right --count "@{u}...HEAD")
  [ "$behind" -eq 0 ] && ok "not behind upstream" || bad "behind upstream by $behind commit(s)"
  [ "$ahead" -eq 0 ] && ok "pushed" || warn "$ahead commit(s) not pushed yet"
else
  warn "no upstream branch"
fi

if git log -1 --format=%B | grep -qiE 'co-authored-by:.*(claude|anthropic)|generated with'; then
  bad "last commit carries AI attribution"
else
  ok "no AI attribution in last commit"
fi

if command -v gitleaks >/dev/null 2>&1; then
  gitleaks git --no-banner -l error --log-opts="-1" . >/dev/null 2>&1 && ok "gitleaks: last commit clean" || bad "gitleaks found a secret in the last commit"
fi

if [ "$ENV" = "production" ]; then
  tag=$(git describe --exact-match --tags HEAD 2>/dev/null || true)
  [ -n "$tag" ] && ok "HEAD is tagged $tag" || bad "production needs HEAD on a release tag (promote a staged tag)"
  if [ -f "$FILE" ]; then
    grep -qE '^\s*backup:\s*\S' "$FILE" && ok "backup step defined" || bad "production has no backup: step in $FILE"
  fi
fi

exit $fail
