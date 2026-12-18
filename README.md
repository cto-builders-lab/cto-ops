# cto-ops

Delivery skills and guard hooks for Claude Code, built around one loop: **PIBCDVRT**, said "Pib-See, Divert!" (Plan, Issues, Build, Commit, Deploy, Verify, Report, Tell).

| Plugin | What it is | Folder |
|---|---|---|
| `cto-ops` | 7 skills: change impact, API contracts, UI flow audit, commit messages, deploy and verify, ship readiness, Bangla text. Listed in the Claude plugin directory. | [plugins/cto-ops](plugins/cto-ops) |
| `cto-guard` | Hooks that ask before live actions and before loosening check configs, plus the MCP review, skill find and skill audit skills | [plugins/cto-guard](plugins/cto-guard) |

## Install

```sh
claude plugin marketplace add cto-builders-lab/cto-ops
claude plugin install cto-ops@cto-ops
claude plugin install cto-guard@cto-ops     # optional: guard hooks, mcp-review, skill-find, skill-audit
```

Update with `claude plugin marketplace update cto-ops`, then restart Claude Code.

## Develop

```sh
bash tools/check.sh                 # manifests, validation, guard tests, directory rules, sizes, secrets, style
git config core.hooksPath .githooks # run the check before every push
```

Plain short sentences. Rules that must hold are scripts, not prose. Skills that deploy, merge or grant access are manual. Bump `version` in the plugin's `plugin.json` and in `.claude-plugin/marketplace.json` together. `plugins/cto-ops` holds only Markdown, JSON and the icon, and its text must pass the directory word rules in `tools/check.sh`. See [docs/directory-review.md](docs/directory-review.md).

## License

MIT. See [LICENSE](LICENSE).
