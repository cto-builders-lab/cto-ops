# Plugin directory review

A record of what the Claude plugin directory refused and what we changed to meet its rules. Newest review first.

## After listing: author and owner (0.4.1, 0.5.1)

cto-ops 0.4.0 passed and went live, but the listing showed "Unknown developer" and a generic icon. `author` and `owner` said "CTO Office", an internal name. They now say Mosthofa Imran, with `url` https://mosthofaimran.com, in both plugin manifests and the marketplace `owner`. The three LICENSE files name the same copyright holder.

If the listing still shows "Unknown developer" after this version, the line comes from the publisher profile or organization verification in the portal, not from `plugin.json`.

## Review 2: cto-ops 0.3.2, refused

**Result:** Validation has warnings. Directory policy failed. The appeal window runs to 10 June 2027. We did not appeal: we fixed the plugin and pushed a new version, which closes any open appeal.

### What the directory objected to

**1. Commands in the plugin's text.** The portal said:

> Remove install steps, download and shell commands, package manager names such as `npm`, variables such as `$TOKEN`, and names of settings or credentials files such as `.mcp.json` from every file, including the README and `plugin.json`. The check matches words, so it can flag harmless text. If the plugin needs the text, say why in an appeal. Web addresses don't stop a new plugin, so they can stay in its next version. Once the plugin is live, they can stop an update that changes its text, unless they're only in the top-level README, changelog, or license, or in link fields such as `homepage`, and no other text names those files or fields.

**2. Files with commands or web addresses.** The portal listed these files and said other files may have the same text:

| File | Reason given |
|---|---|
| `README.md` | settings, credentials, hooks, or agents |
| `skills/mcp-review/SKILL.md` | settings, credentials, hooks, or agents |
| `skills/skill-audit/SKILL.md` | settings, credentials, hooks, or agents |
| `skills/skill-find/SKILL.md` | settings, credentials, hooks, or agents |
| `skills/api-contract/SKILL.md` | install |

The check also flags:
- hook names such as `SessionStart`
- agent file names such as `CLAUDE.md`
- Claude Code options such as `--allowedTools`
- steps that start another AI agent
- options such as `${user_config.name}` in a skill's text
- character codes such as `&#39;`
- code that looks like an address, such as `window.top`
- links that are not plain `[text](target)`

### What we changed (cto-ops 0.4.0, cto-guard 0.5.0)

**Moved three skills to cto-guard.** `mcp-review`, `skill-find` and `skill-audit` exist to read MCP configs, settings files, skill folders and hooks. Their text has to name those files to work, so they cannot pass a word match. They now ship in `cto-guard`, which installs from our own marketplace and is not submitted to the directory. Their text is unchanged.

**Rewrote commands as plain steps** in the seven skills that stay. Claude still runs the right command. It just reads the step in words.

| File | Before | After |
|---|---|---|
| `skills/api-contract/SKILL.md` | One npx command and two generator command lines | Names the generators (openapi-typescript, OpenAPI Generator dart-dio, oapi-codegen) with no commands |
| `skills/change-impact/SKILL.md` | A shell block with three git commands, plus "git grep" and "rollback command" | "Useful evidence from version control" list: callers, churn, branch scope |
| `skills/commit-message/SKILL.md` | A shell block that reads the staged diff and its stats, a short status command, a log format command | The same steps in words |
| `skills/deploy-verify/SKILL.md` | The `$ARGUMENTS` variable, a `Command` column of git, test and secret-scanner commands, `.env` and `*.pem` names, "installed" | The target is "the one the person names". The column became `What to look at`. Secrets are named by kind (environment files, private keys, certificates). |
| `skills/ship-readiness/SKILL.md` | A shell block with three git commands, a named config file, an "AI and agents" lens | Steps in words, "deploy config", an "AI features" lens |
| `skills/bangla-text/SKILL.md` | "voice agent", a Dart package name | "voice bot", "a Unicode normalization library" |
| `templates/DEPLOY.md` | `npm test` and an npm smoke script example | Placeholders: "how this repo runs its tests" |
| `README.md` (plugin) | An Install section with plugin install commands, the words "hooks" and `.mcp.json`, rows for the three moved skills | Install steps removed (they stay in the top-level README, which is outside the plugin). The table lists seven skills. |
| `PRIVACY.md` | `git`, "credential files", the two moved skills | Version control and secret files described in words. The date is now 19 December 2026. |
| `.claude-plugin/plugin.json` | "Ten delivery skills ... MCP and skill reviews" | "Seven delivery skills" and the list without the moved skills |

**Kept on purpose:**
- Web addresses in `plugin.json` link fields and in `PRIVACY.md`. The portal says web addresses do not stop a new plugin. Once the plugin is live, a URL outside the top-level README, changelog, license or link fields can stop an update. If an update is held for this, move the issue link out of `PRIVACY.md` and point to `supportUrl` in words.
- The slash form `/deploy-verify staging` in the README. It is how a person starts the skill, not a shell command or a Claude Code option.

**Added a local check.** `tools/check.sh` now has `directory words:` rules for the plugin folder: install steps, package managers, shell and download, variables, command options, settings and credentials, agent files, hooks, agents, character codes, address-like code and link targets. They are stricter than the portal on purpose. The pre-push hook runs them. Run against the refused 0.3.2 tree, they fail all five files the portal named, plus seven more.

**Version numbers:**

| Item | Version |
|---|---|
| cto-ops | 0.4.0 |
| cto-guard | 0.5.0 |
| Marketplace | 0.5.0 |

**Not seen yet:** the "Other findings from the automatic checks" section, behind the warning result. Add those findings here when they are read.

## Review 1: cto-ops 0.2.0, refused

**Objection:** an unverified organization may not ship hooks, scripts or `allowed-tools` beyond Read, Grep, Glob and LS.

**Change (0.3.0):** split the repo into `plugins/cto-ops` (skills, template, icon) and `plugins/cto-guard` (hooks and scripts). `tools/check.sh` enforces file types, no `#!` files, no hooks, narrow `allowed-tools`, no download-and-run, no `CLAUDE.md`, and an icon. Organization verification is still to apply for, before cto-guard can be listed.
