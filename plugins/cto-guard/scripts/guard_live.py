#!/usr/bin/env python3
"""PreToolUse guard for live actions in Bash commands.

Each rule has a tier:
  hard  irreversible or dangerous: always ask (force push to a protected
        branch, destructive SQL, remote database writes, secret deletes,
        access changes, package publish, infra destroy, hook bypass, guard
        switches).
  soft  routine delivery steps: ask in "on" mode, pass and log in "trusted"
        mode (PR merge, push to a protected branch, tag push, release, deploy,
        secret put, image push, cluster apply).

Mode, highest priority first:
  1. CTO_GUARD environment variable when Claude starts: on | trusted | off
  2. ~/.config/cto-guard/config.json  {"mode": "trusted", "trust": [rule ids]}
     "trust" narrows which soft rules pass in trusted mode (default: all soft).
  3. default: on
A repository can add rules (.claude/guard-patterns) but can never relax the
guard. Lines starting with "!" in guard-patterns are hard rules.

Passed soft actions are appended to ~/.local/state/cto-guard/audit.log.
The guard never blocks on its own errors: it exits 0 with no output.
"""
import datetime
import json
import os
import re
import shlex
import subprocess
import sys

PROTECTED = re.compile(r"^(main|master|production|prod|release(/.*)?)$", re.I)
CONFIG = os.path.expanduser("~/.config/cto-guard/config.json")
AUDIT = os.path.expanduser("~/.local/state/cto-guard/audit.log")
SQL_WRITE = r"\b(insert|update|delete|drop|alter|create|truncate|replace)\b"

# (id, tier, regex, reason). Matched per command segment.
RULES = [
    ("deploy", "soft", r"\bwrangler\b.*\b(deploy|publish)\b(?!.*--env[ =]?(staging|stg|dev|preview)\b)", "Cloudflare deploy outside staging"),
    ("deploy", "soft", r"\bwrangler\b.*\bpages\s+deploy\b.*--branch[ =]?(main|master|production)\b", "Cloudflare Pages production deploy"),
    ("secret-put", "soft", r"\bwrangler\b.*\bsecret\s+put\b", "Worker secret change"),
    ("secret-delete", "hard", r"\bwrangler\b.*\bsecret\s+delete\b", "Worker secret delete"),
    ("merge", "soft", r"\bgh\s+pr\s+merge\b", "Pull request merge"),
    ("release", "soft", r"\bgh\s+release\s+create\b", "GitHub release"),
    ("release", "soft", r"\bakb-release\b|\bdevops/bin/release\b", "Release tool"),
    ("access", "hard", r"\bgh\s+(repo|api)\b.*\b(collaborators|invitations|memberships|teams)\b", "Access change"),
    ("publish", "hard", r"\b(npm|pnpm|yarn)\s+publish\b", "Package publish"),
    ("image-push", "soft", r"\bdocker\s+push\b", "Image push"),
    ("cluster", "soft", r"\bkubectl\b.*\b(apply|rollout|scale)\b", "Kubernetes change"),
    ("cluster-delete", "hard", r"\bkubectl\b.*\bdelete\b", "Kubernetes delete"),
    ("infra", "hard", r"\bterraform\s+(apply|destroy)\b", "Infrastructure change"),
    ("sql-destructive", "hard", r"\b(DROP\s+(TABLE|DATABASE|SCHEMA)|TRUNCATE\s+TABLE)\b", "Destructive SQL"),
    ("hook-bypass", "hard", r"\bgit\b.*\b(commit|push|merge|rebase|am)\b.*(--no-verify|\s-n\b)", "Git hook bypass (--no-verify)"),
    ("hook-bypass", "hard", r"\bgit\b.*-c\s*core\.hooksPath", "Git hook bypass (core.hooksPath override)"),
    ("hook-bypass", "hard", r"\bgit\s+config\b.*\bcore\.hooksPath\b", "Git hooks path change"),
    ("hook-bypass", "hard", r"\b(HUSKY|SKIP_HOOKS|PRE_COMMIT_ALLOW_NO_CONFIG)=", "Git hook bypass (env switch)"),
    ("guard-switch", "hard", r"\bCTO_GUARD=|cto-guard/config", "Guard switch or guard config inside a command"),
]


def segments(cmd):
    """Split a command line into simple commands so words from one part do not
    match a rule meant for another (for example 'git push && cd main')."""
    return [s.strip() for s in re.split(r"&&|\|\||;|\||\n", cmd) if s.strip()]


def current_branch(cwd):
    try:
        out = subprocess.run(["git", "-C", cwd, "rev-parse", "--abbrev-ref", "HEAD"],
                             capture_output=True, text=True, timeout=3)
        return out.stdout.strip() if out.returncode == 0 else ""
    except Exception:
        return ""


def check_push(seg, cwd):
    """Return (id, tier, reason) for a git push segment, or None."""
    if not re.search(r"\bgit\b.*\bpush\b", seg):
        return None
    try:
        toks = shlex.split(seg)
    except ValueError:
        toks = seg.split()
    if "push" not in toks:
        return None
    i = toks.index("push")
    pre, args = toks[:i], toks[i + 1:]
    if "-C" in pre:
        j = pre.index("-C")
        if j + 1 < len(pre):
            cwd = os.path.join(cwd, pre[j + 1])
    flags = [a for a in args if a.startswith("-")]
    force = any(f in ("-f", "--force") or f.startswith("--force") for f in flags)
    positional = [a for a in args if not a.startswith("-")]
    refspecs = positional[1:] if positional else []
    tags = "--tags" in flags or "--follow-tags" in flags or any(
        r.startswith("refs/tags/") or re.match(r"^v\d+(\.\d+)*", r) for r in refspecs)

    targets = []
    for r in refspecs:
        if r.startswith("+"):
            force = True
        r = r.lstrip("+")
        dst = r.split(":", 1)[1] if ":" in r else r
        dst = re.sub(r"^refs/heads/", "", dst)
        if dst == "HEAD":
            dst = current_branch(cwd)
        targets.append(dst)
    if not refspecs:
        targets.append(current_branch(cwd))
    protected = [t for t in targets if t and PROTECTED.match(t)]

    if force and protected:
        return ("force-push-protected", "hard", "Force push to " + ", ".join(protected))
    if force:
        return ("force-push", "soft", "Force push")
    if protected:
        return ("push-protected", "soft", "Push to " + ", ".join(protected))
    if tags:
        return ("tag-push", "soft", "Tag push (may trigger a release)")
    return None


def check_d1(seg):
    if not re.search(r"\bwrangler\b.*\bd1\b.*\bexecute\b.*--remote", seg):
        return None
    if "--file" in seg or re.search(SQL_WRITE, seg, re.I):
        return ("d1-remote-write", "hard", "Remote D1 write")
    return ("d1-remote-read", "soft", "Remote D1 query")


def repo_rules(root):
    out = []
    try:
        with open(os.path.join(root, ".claude", "guard-patterns"), encoding="utf-8") as fh:
            for line in fh:
                line = line.strip()
                if not line or line.startswith("#"):
                    continue
                tier = "hard" if line.startswith("!") else "soft"
                pat = line[1:].strip() if tier == "hard" else line
                out.append(("repo", tier, pat, "Repo rule: " + pat))
    except OSError:
        pass
    return out


def settings():
    mode, trust = "on", None
    try:
        cfg = json.load(open(CONFIG, encoding="utf-8"))
        mode = str(cfg.get("mode", mode)).lower()
        if isinstance(cfg.get("trust"), list):
            trust = set(cfg["trust"])
    except Exception:
        pass
    env = os.environ.get("CTO_GUARD", "").lower()
    if env in ("on", "trusted", "off"):
        mode = env
    return mode, trust


def find(cmd, cwd, root):
    hits = []
    for seg in segments(cmd):
        for h in (check_push(seg, cwd), check_d1(seg)):
            if h:
                hits.append(h)
        for rid, tier, pat, reason in RULES + repo_rules(root):
            try:
                if re.search(pat, seg, re.I | re.S):
                    hits.append((rid, tier, reason))
            except re.error:
                continue
    return hits


def audit(cmd, hits):
    try:
        os.makedirs(os.path.dirname(AUDIT), exist_ok=True)
        with open(AUDIT, "a", encoding="utf-8") as fh:
            fh.write(json.dumps({"at": datetime.datetime.now().isoformat(timespec="seconds"),
                                 "cwd": os.getcwd(), "rules": [h[0] for h in hits],
                                 "command": cmd[:500]}) + "\n")
    except Exception:
        pass


def main():
    mode, trust = settings()
    if mode == "off":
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
    cwd = data.get("cwd") or os.getcwd()
    root = os.environ.get("CLAUDE_PROJECT_DIR") or cwd
    hits = find(cmd, cwd, root)
    if not hits:
        return
    hard = [h for h in hits if h[1] == "hard"]
    soft = [h for h in hits if h[1] == "soft"]
    passable = mode == "trusted" and not hard and all(trust is None or h[0] in trust for h in soft)
    if passable:
        audit(cmd, soft)
        return
    reasons = "; ".join(dict.fromkeys(h[2] for h in (hard or soft)))
    print(json.dumps({"hookSpecificOutput": {
        "hookEventName": "PreToolUse",
        "permissionDecision": "ask",
        "permissionDecisionReason": "cto-guard (" + mode + "): " + reasons + ". Confirm this action.",
    }}))


if __name__ == "__main__":
    try:
        main()
    except Exception:
        pass
    sys.exit(0)
