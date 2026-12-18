---
name: ship-readiness
description: Decide whether an app or release is ready for production from local evidence only, and list exactly what blocks it. Looks at auth, data, payments and webhooks, background jobs, AI features, config and secrets, observability, deploy and rollback, and the user paths that matter. Use when someone asks "is this ready to ship", "what breaks in prod", "audit before launch", "go or no-go", or before a demo, client rollout or public launch.
---

# ship-readiness

Engineering triage, not a compliance certificate. Use local evidence. Do not upload code to outside services or run outside scanners without a yes for that tool.

## 1. Fix the scope

Name what ships: repo, branch or tag, the deployed URL if any, and the users it reaches.

From version control, read the branch and working tree status, the last 20 commits with their tags, and the files changed on this branch compared with the main branch.

## 2. Read the surface that exists

Package scripts, container files, deploy config, CI workflows, `devops/DEPLOY.md`, API routes, webhooks, auth middleware, workers and crons, migrations, environment docs, health endpoints, error reporting, e2e tests.

If a URL is in scope, check it read-only. Use a test account only if one is given.

## 3. Check each lens

Score each lens: **pass**, **risk** (ship with a named owner and date) or **block** (fix first). Every finding names its evidence.

| Lens | Questions |
|---|---|
| Auth | Admin and API routes enforced on the server? Roles checked per action, not per page? Sessions expire? |
| Secrets | None in the client bundle, logs, repo or example output? Rotated after any leak? |
| Data | Migrations reversible or backed up? Unique keys and constraints in place? Deletes soft where they should be? |
| Money and webhooks | Signatures verified? Idempotent on retry? Amounts in integer minor units? |
| Jobs | Retries bounded? Failures visible? Safe to run twice? |
| AI features | Untrusted text kept away from tools that change data? Tool permissions narrow? Cost limits? |
| Limits | Rate limits, upload size and type checks, CORS and CSRF where needed? |
| Observability | Errors reported somewhere a person reads? Health and version endpoints? Logs free of personal data? |
| Deploy | Staging matches production? Rollback written and tried? Backup before data changes? |
| User paths | The top 3 journeys covered by e2e or a recorded manual run? Mobile layout checked? |

## 4. Report

```
Ship: yes | yes with risks | no
Scope: <repo @ ref, URL>

Blocks:
- <finding> (evidence) -> <fix>
Risks:
- <finding> (evidence) -> <owner, date>
Passed: <lenses>
Not checked: <lenses and why>
```

Keep the report to what was proven. If there are blocks, offer to open one issue per block.
