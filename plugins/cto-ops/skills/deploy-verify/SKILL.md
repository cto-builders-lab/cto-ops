---
name: deploy-verify
description: Commit, push, deploy and prove the deploy is live, for any repo, using the repo's devops/DEPLOY.md contract. Staging first, production only by promoting a verified staging tag with a pre-deploy backup. Ends with a short report and an offer to tell the team. This is the C, D and V of the PIBCDVRT loop.
disable-model-invocation: true
argument-hint: "[staging|production] [notes]"
---

# deploy-verify

Target environment: the one the person names after the skill name. Default `staging`.

## 1. Read the contract

Read `devops/DEPLOY.md`. Its frontmatter names, per environment: the branch or tag rule, the deploy step, the backup step (production), the base URL, the health path, the version path, the rollback step, and how to run the tests and smoke tests.

If the file is missing, stop. Offer to create it from `templates/DEPLOY.md` in this plugin, filled from what the repo already shows (package scripts, deploy config, existing devops notes). Do not guess a deploy step.

## 2. Commit (C)

- Show the working tree status and a one-line summary of the diff.
- Commit in a human voice: what changed and why. No AI attribution, no Co-Authored-By, no "Generated with".
- Never commit secrets: environment files, private keys, certificates or secret folders.

## 3. Preflight

Run each check and print `ok` or `FAIL` per line. Any FAIL stops the run: report it and the fix, do not work around it.

| Check | What to look at | Pass when |
|---|---|---|
| Contract | `devops/DEPLOY.md` | file exists |
| Clean tree | working tree status | nothing uncommitted |
| Where | current branch and short commit sha | branch matches the contract |
| Up to date | fetch the remote, then count commits behind and ahead of the upstream branch | 0 behind |
| Pushed | same count | 0 ahead, or push first |
| No attribution | the last commit message | no Co-Authored-By for an AI tool, no "Generated with" |
| Secrets | the last commit, with the secret scanner the repo uses, if any | no findings |
| Production only: tag | HEAD | sits exactly on a release tag |
| Production only: backup | the contract | `backup:` names a step |

## 4. Deploy (D)

- Run the tests named in the contract. Red tests stop the run.
- Staging: run the staging deploy step.
- Production: only when all of these hold:
  1. The same commit is live and verified on staging.
  2. HEAD is on a release tag.
  3. The backup step ran and its output names a readable dump. Show its path.
  4. The person said yes in this session to this production deploy.
- If the repo has its own release tool, use it in place of raw steps.

## 5. Verify (V)

| Check | What to look at | Pass when |
|---|---|---|
| Health | Request `<url><health>` with a 20 second timeout and read the status code and response time | 2xx or 3xx |
| Version | Request `<url><version>` and read the body | body contains the short commit sha |
| Smoke | the smoke tests from the contract, if any | pass |

A failed verify is a failed deploy. Say so plainly and give the rollback step from the contract. Do not roll back without a yes.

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
