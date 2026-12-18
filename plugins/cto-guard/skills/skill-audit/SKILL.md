---
name: skill-audit
description: Take stock of the skills in this project and the plugins the person points to, and grade each one for trigger quality, size, overlap, safety and freshness, then propose keep, fix, merge or retire. Use when someone asks to review, clean up, audit or rank their skills, when sessions feel slow or skills fire at the wrong time, or before a plugin release.
disable-model-invocation: true
---

# skill-audit

Read-only. Change nothing without a yes.

## 1. Inventory

Scope is the current project by default: every `SKILL.md` under `.claude/skills/` and under any plugin folders in the repo. To include personal skills or installed plugins, ask the person which folders to read and read only those.

Use Glob for `**/SKILL.md` in each folder in scope. For each file, read the frontmatter and note:

- name, folder, number of lines
- description length
- whether it has `scripts/` or `references/`
- `disable-model-invocation`, `allowed-tools`, `hooks`
- duplicate names across folders

## 2. Grade each skill

| Check | Good | Fix when |
|---|---|---|
| Trigger | Description says what it does and the phrases that should start it | Vague ("helps with X"), or so broad it fires everywhere |
| Size | SKILL.md under 500 lines, detail in `references/` | One long file |
| Safety | Skills that deploy, merge, grant access or move money start only by hand | They can start on their own |
| Tools | `allowed-tools` as narrow as the job | Broad shell access pre-approved |
| Overlap | One skill per job | Two skills with near-identical descriptions |
| Freshness | Paths, hosts and commands still exist | References to moved repos, dead URLs, removed tools |
| House rules | No AI attribution, plain sentences, no secrets | Any breach |

Spot-check freshness: open two paths or commands the skill names and confirm they exist.

## 3. Report

```
Skills: <n>  (by folder: ...)

Fix:
- <skill>: <check> -> <change>
Merge:
- <a> + <b> -> <kept name>
Retire:
- <skill>: <reason>
Keep: <n>
```
