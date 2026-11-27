---
name: skill-find
description: Before writing a new skill, plugin, hook or helper script, search what already exists (installed plugins, personal and project skills, the repo itself) and decide reuse, extend or build. Vets any outside candidate before it is used. Use when someone says "make a skill for", "is there a skill that", "automate this", or before starting any new skill.
---

# skill-find

Build a new skill only when nothing close exists.

## 1. Search what we have

```sh
# personal and project skills
ls ~/.claude/skills
find . -path '*/.claude/skills/*/SKILL.md' -not -path '*/node_modules/*'
# installed plugins and what they hold
claude plugin list
claude plugin details <name>
# names and descriptions, for a keyword
grep -rl --include=SKILL.md -i "<keyword>" ~/.claude/skills ~/.claude/plugins/cache .
```

Also check the repo for an existing script or Make or just target that does the job.

## 2. Decide

| Found | Do |
|---|---|
| A skill that does it | Use it. Tell the person its name. |
| One that does most of it | Extend it in place. Bump its plugin version. |
| Two that overlap | Merge into one and leave a short note in the other's description. |
| Nothing | Build new, in the plugin or repo where it belongs. |

## 3. Vet anything from outside

Before using or copying a skill, plugin or script from the internet:

- Read every file. Note hooks, scripts, network calls, package installs, shell commands that fetch and run remote code, writes outside the repo, and anything run on every tool call.
- Check the licence. If it requires a notice, either keep the notice or write our own version from the idea.
- Take the idea, not the package: write it in our format, with our rules (no AI attribution, plain sentences, gates in scripts).

## Report

```
Need: <one line>
Found: <skill or plugin, where>   or   none
Decision: use | extend <name> | merge <a,b> | build <plugin>/<name>
Risks in outside sources: <list, or none>
```
