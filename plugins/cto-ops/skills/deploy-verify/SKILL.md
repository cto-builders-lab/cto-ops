---
name: deploy-verify
description: Commit, push, deploy and prove the deploy is live, for any repo, using the repo's devops/DEPLOY.md contract. Staging first, production only by promoting a verified staging tag with a pre-deploy backup. Ends with a short report and an offer to tell the team. This is the C, D and V of the PIBCDVRT loop.
disable-model-invocation: true
argument-hint: "[staging|production] [notes]"
---

# deploy-verify

Target environment: `$ARGUMENTS` (default `staging`).

## 1. Read the contract

Read `devops/DEPLOY.md`. Its frontmatter names, per environment: the branch or tag rule, the deploy command, the backup command (production), the base URL, the health path, the version path, the rollback command, and the test and smoke commands.

If the file is missing, stop. Offer to create it from `templates/DEPLOY.md` in this plugin, filled from what the repo already shows (package scripts, deploy config files, existing devops notes). Do not guess a deploy command.

## 2. Commit (C)

- Show `git status` and a one-line summary of the diff.
- Commit in a human voice: what changed and why. No AI attribution, no Co-Authored-By, no "Generated with".
- Never commit `.env`, keys, `.secrets/` or `*.pem`.

## 3. Preflight

Run each check and print `ok` or `FAIL` per line. Any FAIL stops the run: report it and the fix, do not work around it.

| Check | Command | Pass when |
|---|---|---|
| Contract | `test -f devops/DEPLOY.md` | file exists |
| Clean tree | `git status --porcelain` | no output |
| Where | `git rev-parse --abbrev-ref HEAD` and `git rev-parse --short HEAD` | branch matches the contract |
| Up to date | `git fetch origin` then `git rev-list --left-right --count @{u}...HEAD` | first number is 0 |
| Pushed | same command | second number is 0, or push first |
| No attribution | `git log -1 --format=%B` | no Co-Authored-By for an AI tool, no "Generated with" |
| Secrets | `gitleaks git --log-opts=-1 .` if gitleaks is installed | no findings |
| Production only: tag | `git describe --exact-match --tags HEAD` | prints a release tag |
| Production only: backup | read the contract | `backup:` names a command |

## 4. Deploy (D)

- Run the tests command from the contract. Red tests stop the run.
- Staging: run the staging deploy command.
- Production: only when all of these hold:
  1. The same commit is live and verified on staging.
  2. HEAD is on a release tag.
  3. The backup command ran and its output names a readable dump. Show its path.
  4. The person said yes in this session to this production deploy.
- If the repo has its own release tool (for example a `devops/bin/release` script), use it instead of raw commands.

## 5. Verify (V)

| Check | Command | Pass when |
|---|---|---|
| Health | Request `<url><health>` with a 20 second timeout and read the status code and response time | 2xx or 3xx |
| Version | Request `<url><version>` and read the body | body contains the short commit sha |
| Smoke | the smoke command from the contract, if any | passes |

A failed verify is a failed deploy. Say so plainly and give the rollback command from the contract. Do not roll back without a yes.

## 6. Report

Reply with this block and nothing longer:

```
Deploy <env>: <passed|failed>
Commit: <sha> <subject>
URL: <url>  health <code>  version <match|mismatch>
Tests: <passed|failed>  Smoke: <passed|failed|none>
Backup: <path or n/a>
Next: <one line>
```

Then offer the Tell step: a short team note in plain English for the channel named in the contract (`notify:`). Draft it. Send only on a yes.
