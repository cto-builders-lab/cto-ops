# cto-ops

Delivery skills and safety guards for Claude Code. Built around one loop that most software work follows: **PIBCDVRT**, said "Pib-See, Divert!" (Plan It, Build Clean, then DiVeRT).

| | Step | Skills |
|---|---|---|
| P | Plan | `change-impact` |
| I | Issues | (your issue tracker) |
| B | Build | `api-contract`, `ui-flow-audit`, `bangla-text` |
| C | Commit | `commit-message` |
| D | Deploy | `deploy-verify` |
| V | Verify | `deploy-verify`, `ship-readiness`, `ui-flow-audit` |
| R | Report | report blocks built into each skill |
| T | Tell | `deploy-verify` drafts the team note, you send it |

## Install

```sh
claude plugin marketplace add cto-builders-lab/cto-ops
claude plugin install cto-ops@cto-ops
```

Update with `claude plugin marketplace update cto-ops`, then restart Claude Code.

## Skills

Describe the job and Claude picks the skill, or type `/<name>`. Skills marked **manual** start only when you type the command.

| Skill | Use it for | Example prompt |
|---|---|---|
| `change-impact` | Blast radius of a change before it is built, and plan vs actual diff after | "What does renaming `order.total` affect?" |
| `api-contract` | One OpenAPI, AsyncAPI or Protobuf file as the source of truth, typed clients, breaking change check | "Add a refund endpoint used by web and Android" |
| `ui-flow-audit` | Buttons that do nothing, forms that reset, state that cancels itself (React, Flutter) | "Reorder sometimes shows an empty cart" |
| `commit-message` | Conventional Commit message from the staged diff, human voice, no AI attribution | "Write the commit message" |
| `deploy-verify` **manual** | Commit, preflight, deploy staging then production, prove it is live, short report | `/deploy-verify staging` |
| `ship-readiness` | Go or no-go for a release from local evidence, with blocks and risks | "Is this ready for the client demo?" |
| `mcp-review` | Static safety review of MCP servers: pinning, inline tokens, broad scope | "Is our .mcp.json safe?" |
| `skill-find` | Check what already exists before building a new skill or script | "Make a skill that drafts release notes" |
| `skill-audit` **manual** | Inventory and grade every loaded skill, propose fix, merge or retire | `/skill-audit` |
| `bangla-text` | Bangla text done right: NFC, digits, BDT and lakh grouping, search, sorting, fonts, SMS length | "Bangla names don't match in search" |

### deploy-verify

1. Add `devops/DEPLOY.md` to your repo. Start from [`templates/DEPLOY.md`](templates/DEPLOY.md): deploy, backup and rollback commands, URLs, health and version paths, test and smoke commands.
2. `/deploy-verify staging`: commit (asks first), preflight, tests, deploy, health and version check, smoke tests, report.
3. `/deploy-verify production`: only after staging is verified. Needs a release tag, a backup that names a readable dump, and your yes.

```
Deploy staging: passed
Commit: a1b2c3d fix(cart): keep items on store switch
URL: https://stg.example.com  health 200  version match
Tests: passed  Smoke: passed
Backup: n/a
Next: promote v1.8.2 to production
```

## Guards

Two hooks run before Claude acts. They do not block: they ask you to confirm.

**Live actions (Bash):** production deploys, remote database writes, secret changes, pushes to main, master, release or production, tag pushes, force pushes, PR merges, releases, access changes, package and image publishes, Kubernetes and Terraform changes, destructive SQL, git hook bypasses (`--no-verify`, `-c core.hooksPath`, `HUSKY=0`), and guard switches inside a command.

**Check configs (Edit and Write):** changes to an existing lint, format, type, test, secret-scan, git hook or Claude settings file. Stops "loosen the check instead of fixing the code". New files are not affected.

Tune them:

- Repo rules: one regex per line in `<repo>/.claude/guard-patterns` ([template](templates/guard-patterns)).
- Off for one session: start with `CTO_GUARD=off claude`. Claude cannot switch it off from inside a command.
- In an unattended cloud run a guarded action waits for a person. Production work stays with people.

## What runs on your machine

Everything is readable Python and shell, no compiled or minified code.

| File | When it runs | Network |
|---|---|---|
| `scripts/guard_live.py` | Before every Bash command | none |
| `scripts/guard_config.py` | Before every Edit or Write | none |
| `scripts/preflight.sh` | When `deploy-verify` runs | `git fetch` from your own remote |
| `scripts/verify_live.sh` | When `deploy-verify` runs | HTTP requests to the URLs in your `DEPLOY.md` |
| `skills/skill-audit/scripts/inventory.py` | When `skill-audit` runs | none |

The plugin sends no data anywhere, stores nothing outside your repo, installs nothing and does not change your permission settings. Requires `python3`, `git` and `curl`. `gitleaks` is used by preflight when installed.

## Test

```sh
bash evals/guard_test.sh    # 26 cases for both guards
bash tools/check.sh         # manifests, plugin validation, guard tests, sizes, secrets, style
```

## Contributing

Plain short sentences. Rules that must hold are scripts, not prose. Skills that deploy, merge or grant access are manual. Bump `version` in both `.claude-plugin/plugin.json` and `.claude-plugin/marketplace.json`. Run both test commands before a pull request.

## License

MIT. See [LICENSE](LICENSE).
