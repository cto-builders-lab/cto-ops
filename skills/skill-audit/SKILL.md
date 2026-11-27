---
name: skill-audit
description: Take stock of every skill this machine loads (plugins, personal, project) and grade each one for trigger quality, size, overlap, safety and freshness, then propose keep, fix, merge or retire. Use when someone asks to review, clean up, audit or rank their skills, when sessions feel slow or skills fire at the wrong time, or before a plugin release.
disable-model-invocation: true
allowed-tools: Bash(python3 ${CLAUDE_SKILL_DIR}/scripts/inventory.py *)
---

# skill-audit

## 1. Inventory

```sh
python3 ${CLAUDE_SKILL_DIR}/scripts/inventory.py ~/.claude/skills ~/.claude/plugins/cache .
```

It prints one row per SKILL.md: name, source, lines, description length, scripts, hooks in frontmatter, `disable-model-invocation`, last change date, and duplicate names. It reads files only.

## 2. Grade each skill

| Check | Good | Fix when |
|---|---|---|
| Trigger | Description says what it does and the phrases that should start it | Vague ("helps with X"), or so broad it fires everywhere |
| Size | SKILL.md under 500 lines, detail in `references/` | One long file |
| Gates | Rules that must hold are scripts | Rules only in prose for deploy, merge, access, money |
| Safety | Live actions behind `disable-model-invocation` and the guard | Auto-invocable skill that deploys, merges or grants access |
| Overlap | One skill per job | Two skills with near-identical descriptions |
| Freshness | Paths, hosts and commands still exist | References to moved repos, dead URLs, removed tools |
| House rules | No AI attribution, plain sentences, no em dashes, no secrets | Any breach |

Spot-check freshness: open two paths or commands the skill names and confirm they exist.

## 3. Report

```
Skills: <n>  (plugins <n>, personal <n>, project <n>)

Fix:
- <skill>: <check> -> <change>
Merge:
- <a> + <b> -> <kept name>
Retire:
- <skill>: <reason>
Keep: <n>
```

Change nothing without a yes. Plugin changes go through a version bump and the plugin checks.
