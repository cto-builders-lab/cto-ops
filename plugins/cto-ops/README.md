# cto-ops

Delivery skills for Claude Code. Built around one loop that most software work follows: **PIBCDVRT**, said "Pib-See, Divert!" (Plan It, Build Clean, then DiVeRT): Plan, Issues, Build, Commit, Deploy, Verify, Report, Tell.

This plugin is skills only: Markdown instructions and a template. It runs no hooks or scripts of its own. For guard hooks that ask before live actions, add the companion plugin `cto-guard` from the same repository.

## Install

In Claude Code:

```
/plugin install cto-ops --marketplace cto-builders-lab/cto-ops
```

Or from a terminal:

```sh
claude plugin marketplace add cto-builders-lab/cto-ops
claude plugin install cto-ops@cto-ops
```

## Skills

Describe the job and Claude picks the skill, or type `/<name>`. Skills marked **manual** start only when you type the command.

| Skill | Step | Use it for | Example prompt |
|---|---|---|---|
| `change-impact` | Plan, Verify | Blast radius of a change before it is built, and plan vs actual diff after | "What does renaming `order.total` affect?" |
| `api-contract` | Build | One OpenAPI, AsyncAPI or Protobuf file as the source of truth, typed clients, breaking change check | "Add a refund endpoint used by web and Android" |
| `ui-flow-audit` | Build, Verify | Buttons that do nothing, forms that reset, state that cancels itself (React, Flutter) | "Reorder sometimes shows an empty cart" |
| `commit-message` | Commit | Conventional Commit message from the staged diff, human voice, no AI attribution | "Write the commit message" |
| `deploy-verify` **manual** | Deploy, Verify | Commit, preflight, deploy staging then production, prove it is live, short report | `/deploy-verify staging` |
| `ship-readiness` | Verify | Go or no-go for a release from local evidence, with blocks and risks | "Is this ready for the client demo?" |
| `mcp-review` | General | Static safety review of MCP servers: pinning, inline tokens, broad scope | "Is our .mcp.json safe?" |
| `skill-find` | General | Check what already exists before building a new skill or script | "Make a skill that drafts release notes" |
| `skill-audit` **manual** | General | Inventory and grade skills, propose fix, merge or retire | `/skill-audit` |
| `bangla-text` | Build | Bangla text done right: NFC, digits, BDT and lakh grouping, search, sorting, fonts, SMS length | "Bangla names don't match in search" |

## deploy-verify

1. Add `devops/DEPLOY.md` to your repo. Start from [`templates/DEPLOY.md`](templates/DEPLOY.md): deploy, backup and rollback commands, URLs, health and version paths, test and smoke commands.
2. `/deploy-verify staging`: commit (asks first), preflight checks, tests, deploy, health and version check, smoke tests, report.
3. `/deploy-verify production`: only after staging is verified. Needs a release tag, a backup that names a readable dump, and your yes.

```
Deploy staging: passed
Commit: a1b2c3d fix(cart): keep items on store switch
URL: https://stg.example.com  health 200  version match
Tests: passed  Smoke: passed
Backup: n/a
Next: promote v1.8.2 to production
```

## Data and privacy

The skills send no data anywhere and store nothing outside your repo. Commands Claude runs while following them use your own tools: `git` against your own remote, and HTTP requests to the URLs you put in `DEPLOY.md`. `mcp-review` and `skill-audit` read only project files unless you point them at other folders.

## Privacy

See [PRIVACY.md](PRIVACY.md). Short version: no data collected, sent or stored.

## License

MIT. See [LICENSE](LICENSE).
