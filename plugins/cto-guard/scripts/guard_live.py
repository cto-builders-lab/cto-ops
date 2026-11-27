#!/usr/bin/env python3
"""PreToolUse guard for live actions.

Reads the hook JSON on stdin. If the Bash command matches a live-action
pattern (production deploy, push to a release branch, tag push, PR merge,
remote database write, package publish), it returns permissionDecision
"ask" so a human confirms. In an unattended cloud run that means the run
waits instead of shipping.

Repos can add their own patterns, one extended regex per line, in
.claude/guard-patterns (lines starting with # are comments).

Set CTO_GUARD=off in the environment that starts Claude to disable it.
The guard never blocks on its own errors: it exits 0 with no output.
"""
import json
import os
import re
import sys

PATTERNS = [
    (r"\bwrangler\b.*\b(deploy|publish)\b(?!.*--env[ =]?(staging|stg|dev|preview))", "Cloudflare deploy outside staging"),
    (r"\bwrangler\b.*\bpages\s+deploy\b.*--branch[ =]?(main|master|production)\b", "Cloudflare Pages production deploy"),
    (r"\bwrangler\b.*\bd1\b.*\bexecute\b.*--remote", "Remote D1 write"),
    (r"\bwrangler\b.*\bsecret\s+(put|delete)\b", "Worker secret change"),
    (r"\bgit\b.*\bpush\b.*\b(main|master|release|production|prod)\b", "Push to a protected branch"),
    (r"\bgit\b.*\bpush\b.*(--tags|\brefs/tags/|\sv\d+\.\d+)", "Tag push (may trigger a release)"),
    (r"\bgit\b.*\bpush\b.*(\s-f\b|--force)", "Force push"),
    (r"\bgh\s+pr\s+merge\b", "Pull request merge"),
    (r"\bgh\s+release\s+create\b", "GitHub release"),
    (r"\bgh\s+(repo|api)\b.*\b(collaborators|invitations|memberships)\b", "Access change"),
    (r"\b(npm|pnpm|yarn)\s+publish\b", "Package publish"),
    (r"\bdocker\s+push\b", "Image push"),
    (r"\bkubectl\b.*\b(apply|delete|rollout|scale)\b", "Kubernetes change"),
    (r"\b(DROP\s+(TABLE|DATABASE)|TRUNCATE\s+TABLE)\b", "Destructive SQL"),
    (r"\bterraform\s+(apply|destroy)\b", "Infrastructure change"),
    (r"\bgit\b.*\b(commit|push|merge|rebase|am)\b.*(--no-verify|\s-n\b)", "Git hook bypass (--no-verify)"),
    (r"\bgit\b.*-c\s*core\.hooksPath", "Git hook bypass (core.hooksPath override)"),
    (r"\bgit\s+config\b.*\bcore\.hooksPath\b", "Git hooks path change"),
    (r"\b(HUSKY|SKIP_HOOKS|PRE_COMMIT_ALLOW_NO_CONFIG)=", "Git hook bypass (env switch)"),
    (r"\bCTO_GUARD=", "Guard switch inside a command"),
]


def repo_patterns():
    root = os.environ.get("CLAUDE_PROJECT_DIR") or os.getcwd()
    path = os.path.join(root, ".claude", "guard-patterns")
    out = []
    try:
        with open(path, encoding="utf-8") as fh:
            for line in fh:
                line = line.strip()
                if line and not line.startswith("#"):
                    out.append((line, "Repo rule: " + line))
    except OSError:
        pass
    return out


def main():
    if os.environ.get("CTO_GUARD", "").lower() == "off":
        return
    try:
        data = json.load(sys.stdin)
    except Exception:
        return
    if data.get("tool_name") != "Bash":
        return
    cmd = (data.get("tool_input") or {}).get("command", "")
    if not cmd:
        return
    for pattern, reason in PATTERNS + repo_patterns():
        try:
            if re.search(pattern, cmd, re.IGNORECASE | re.DOTALL):
                print(json.dumps({
                    "hookSpecificOutput": {
                        "hookEventName": "PreToolUse",
                        "permissionDecision": "ask",
                        "permissionDecisionReason": "cto-ops guard: " + reason + ". Confirm this live action.",
                    }
                }))
                return
        except re.error:
            continue


if __name__ == "__main__":
    try:
        main()
    except Exception:
        pass
    sys.exit(0)
