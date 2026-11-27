---
name: deploy-verify
description: Commit, push, deploy and prove the deploy is live, for any repo, using the repo's devops/DEPLOY.md contract. Staging first, production only by promoting a verified staging tag with a pre-deploy backup. Ends with a short report and an offer to tell the team. This is the C, D and V of the PIBCDVRT loop.
disable-model-invocation: true
argument-hint: "[staging|production] [notes]"
allowed-tools: Bash(bash ${CLAUDE_SKILL_DIR}/../../scripts/preflight.sh *), Bash(bash ${CLAUDE_SKILL_DIR}/../../scripts/verify_live.sh *), Bash(git status *), Bash(git log *), Bash(git diff *)
---

# deploy-verify

Target environment: `$ARGUMENTS` (default `staging`).

## 1. Read the contract

Read `devops/DEPLOY.md`. Its frontmatter names, per environment: the branch or tag rule, the deploy command, the backup command (production), the base URL, the health path, the version path, and the test and smoke commands.

If the file is missing, stop. Offer to create it from the template `${CLAUDE_SKILL_DIR}/../../templates/DEPLOY.md`, filled from what the repo already shows (package.json scripts, wrangler.toml, workflows, existing devops notes). Do not guess a deploy command.

## 2. Commit (C)

- Show `git status` and a one-line summary of the diff.
- Commit in a human voice: what changed and why. No AI attribution, no Co-Authored-By, no "Generated with".
- Never commit `.env`, keys, `.secrets/` or `*.pem`.

## 3. Preflight

Run `bash ${CLAUDE_SKILL_DIR}/../../scripts/preflight.sh <env>`. Any FAIL stops the run. Report the failing lines and the fix. Do not work around a FAIL.

## 4. Deploy (D)

- Run the tests command from the contract. Red tests stop the run.
- Staging: run the staging deploy command.
- Production: only when all of these hold:
  1. The same commit is live and verified on staging.
  2. HEAD is on a release tag.
  3. The backup command ran and its output names a readable dump. Show its path.
  4. The person said yes in this session to this production deploy.
- The cto-ops guard hook asks for confirmation on live commands. Never try to get around it.
- If the repo has its own release tool (for example a `devops/bin/release` script), use it instead of raw commands.

## 5. Verify (V)

- Run `bash ${CLAUDE_SKILL_DIR}/../../scripts/verify_live.sh <url> <health> <short-sha> <version-path>`.
- Run the smoke command from the contract if there is one (Playwright `@smoke` or similar).
- A failed verify is a failed deploy. Say so plainly and give the rollback command from the contract. Do not roll back without a yes.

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
