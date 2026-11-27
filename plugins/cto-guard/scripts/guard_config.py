#!/usr/bin/env python3
"""PreToolUse guard for Edit and Write on check configs.

Asks a person before changing an existing lint, format, type, test, secret-scan,
git-hook or Claude guard config. Agents sometimes loosen a check to make it pass
instead of fixing the code. New files are allowed. Never blocks on its own errors.
Set CTO_GUARD=off in the environment that starts Claude to disable it.
"""
import fnmatch
import json
import os
import sys

NAMES = [
    ".eslintrc*", "eslint.config.*", ".prettierrc*", "prettier.config.*", "biome.json*",
    "tsconfig*.json", "jsconfig.json", ".stylelintrc*",
    "jest.config.*", "vitest.config.*", "playwright.config.*", "cypress.config.*", "karma.conf.*",
    "ruff.toml", ".ruff.toml", ".flake8", "mypy.ini", ".pylintrc", "pytest.ini", "tox.ini", "setup.cfg",
    ".golangci.y*ml", "analysis_options.yaml", "detekt.yml", ".swiftlint.yml", "phpstan.neon*", "phpunit.xml*",
    ".gitleaks.toml", ".pre-commit-config.yaml", ".editorconfig", "commitlint.config.*", ".lintstagedrc*",
    "guard-patterns", "hooks.json",
]
PATH_PARTS = [os.sep + ".githooks" + os.sep, os.sep + ".husky" + os.sep]
CLAUDE_FILES = [os.path.join(".claude", "settings.json"), os.path.join(".claude", "settings.local.json")]


def protected(path):
    base = os.path.basename(path)
    if any(fnmatch.fnmatch(base, n) for n in NAMES):
        return "check config " + base
    if any(part in path for part in PATH_PARTS):
        return "git hook " + base
    if any(path.endswith(c) for c in CLAUDE_FILES):
        return "Claude settings"
    if os.path.join(".config", "cto-guard") in path:
        return "cto-guard config"
    return None


def main():
    if os.environ.get("CTO_GUARD", "").lower() == "off":
        return
    try:
        data = json.load(sys.stdin)
    except Exception:
        return
    if data.get("tool_name") not in ("Edit", "Write", "MultiEdit"):
        return
    path = (data.get("tool_input") or {}).get("file_path", "")
    if not path or not os.path.exists(path):
        return
    what = protected(path)
    if what:
        print(json.dumps({"hookSpecificOutput": {
            "hookEventName": "PreToolUse",
            "permissionDecision": "ask",
            "permissionDecisionReason": "cto-ops guard: change to " + what
            + ". Fix the code rather than loosen the check, unless the person asked for this change.",
        }}))


if __name__ == "__main__":
    try:
        main()
    except Exception:
        pass
    sys.exit(0)
