# cto-guard

Guard hooks for Claude Code. They run before Claude acts and ask you to confirm risky steps. They never block silently and never change your settings.

## What it asks about

**Live actions (before any Bash command):** production deploys, remote database writes, secret changes, pushes to main, master, release or production, tag pushes, force pushes, PR merges, releases, access changes, package and image publishes, Kubernetes and Terraform changes, destructive SQL, git hook bypasses (`--no-verify`, `-c core.hooksPath`, `HUSKY=0`), and guard switches inside a command.

**Check configs (before Edit or Write):** changes to an existing lint, format, type, test, secret-scan, git hook or Claude settings file. Stops "loosen the check instead of fixing the code". New files are not affected.

## Skills

Three skills live here, not in `cto-ops`, because their job is to read MCP configs, skill folders and hook settings. The plugin directory does not list skills whose text names those files.

| Skill | Use it for | Example prompt |
|---|---|---|
| `mcp-review` | Static safety review of MCP servers: pinning, inline tokens, broad scope | "Is our .mcp.json safe?" |
| `skill-find` | Check what already exists before building a new skill or script | "Make a skill that drafts release notes" |
| `skill-audit` **manual** | Inventory and grade skills, propose fix, merge or retire | `/skill-audit` |

## Install

```sh
claude plugin marketplace add cto-builders-lab/cto-ops
claude plugin install cto-guard@cto-ops
```

## Modes

| Mode | Routine delivery (merge, push to main or release, tag, release, deploy, secret put, image push) | Dangerous (force push to a protected branch, remote DB write, secret delete, access change, publish, infra, destructive SQL, hook bypass) |
|---|---|---|
| `on` (default) | asks | asks |
| `trusted` | passes, written to the audit log | asks |
| `off` | passes | passes |

Pick a mode in your own config, `~/.config/cto-guard/config.json`:

```json
{ "mode": "trusted" }
```

Narrow what trusted mode lets through with rule ids: `merge`, `push-protected`, `tag-push`, `release`, `deploy`, `secret-put`, `image-push`, `cluster`, `force-push`, `d1-remote-read`.

```json
{ "mode": "trusted", "trust": ["merge", "push-protected", "deploy"] }
```

Or set it for one session: `CTO_GUARD=trusted claude` (or `on`, `off`). The environment wins over the file.

Claude cannot change the mode: commands that set `CTO_GUARD` or touch the guard config are always asked, and so are edits to the config file. A repository can add rules but never relax the guard.

Passed actions in trusted mode are appended to `~/.local/state/cto-guard/audit.log`, one JSON line each, so you can review what a long task merged, pushed or deployed.

## Precise matching

- A push asks only when its target is `main`, `master`, `production`, `prod` or `release/*`, read from the refspec, or from the current branch for a bare `git push`. `feature/main-menu` does not match.
- Chained commands are checked part by part, so `git push && cd main` does not match.
- Remote D1 queries are split: reads are routine, writes and `--file` runs are dangerous.

## Repo rules

One regex per line in `<repo>/.claude/guard-patterns` ([template](templates/guard-patterns.txt)). Rules are routine by default. Start a line with `!` to make it dangerous (always asked).

In an unattended cloud run an asked action waits for a person.

## What runs on your machine

Readable Python and shell only. Requires `python3`.

| File | When | Network |
|---|---|---|
| `scripts/guard_live.py` | Before every Bash command | none |
| `scripts/guard_config.py` | Before every Edit or Write | none |
| `scripts/preflight.sh` | Only if you run it | `git fetch` from your own remote |
| `scripts/verify_live.sh` | Only if you run it | HTTP to the URL you pass |
| `scripts/skill_inventory.py` | Only if you run it (helper for `skill-audit`) | none |

## Test

```sh
bash evals/guard_test.sh   # 54 cases across on, trusted, off and the config file
```

## License

MIT. See [LICENSE](LICENSE).
