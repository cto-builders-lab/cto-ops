# cto-guard

Guard hooks for Claude Code. They run before Claude acts and ask you to confirm risky steps. They never block silently and never change your settings.

## What it asks about

**Live actions (before any Bash command):** production deploys, remote database writes, secret changes, pushes to main, master, release or production, tag pushes, force pushes, PR merges, releases, access changes, package and image publishes, Kubernetes and Terraform changes, destructive SQL, git hook bypasses (`--no-verify`, `-c core.hooksPath`, `HUSKY=0`), and guard switches inside a command.

**Check configs (before Edit or Write):** changes to an existing lint, format, type, test, secret-scan, git hook or Claude settings file. Stops "loosen the check instead of fixing the code". New files are not affected.

## Install

```sh
claude plugin marketplace add cto-builders-lab/cto-ops
claude plugin install cto-guard@cto-ops
```

## Tune

- Repo rules: one regex per line in `<repo>/.claude/guard-patterns` ([template](templates/guard-patterns.txt)).
- Off for one session: start with `CTO_GUARD=off claude`. Claude cannot switch it off from inside a command.
- In an unattended cloud run a guarded action waits for a person.

## What runs on your machine

Readable Python and shell only. Requires `python3`.

| File | When | Network |
|---|---|---|
| `scripts/guard_live.py` | Before every Bash command | none |
| `scripts/guard_config.py` | Before every Edit or Write | none |
| `scripts/preflight.sh` | Only if you run it | `git fetch` from your own remote |
| `scripts/verify_live.sh` | Only if you run it | HTTP to the URL you pass |
| `scripts/skill_inventory.py` | Only if you run it | none |

## Test

```sh
bash evals/guard_test.sh   # 26 cases
```

## License

MIT. See [LICENSE](LICENSE).
