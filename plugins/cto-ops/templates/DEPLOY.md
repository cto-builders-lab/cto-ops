---
title: Deploy contract
type: deploy
project: <project-name>
notify: "#deployments"
tests: "<how this repo runs its tests>"
smoke: "<how this repo runs its smoke tests, or none>"
environments:
  staging:
    branch: staging
    deploy: "<staging deploy step>"
    url: https://stg.example.com
    health: /healthz
    version: /version
    rollback: "<staging rollback step>"
  production:
    rule: promote a verified staging tag only
    deploy: "<production deploy step or release tool>"
    backup: "<step that writes a readable pre-deploy dump and prints its path>"
    url: https://example.com
    health: /healthz
    version: /version
    rollback: "<production rollback step>"
---

# Deploy contract

The `deploy-verify` skill (plugin `cto-ops`) reads the frontmatter above. Keep it true.

## How a change reaches production

1. Merge to `staging`. The staging deploy runs.
2. Verify on staging: health, version shows the commit, smoke tests pass.
3. Tag the verified commit (`vX.Y.Z`).
4. Production deploy from the tag, after the backup step writes a readable dump.
5. Verify on production. Tell the team.

## Notes

- Secrets live in the hosting platform or the CI secret store, never in this file.
- `/version` returns the deployed commit sha so a deploy can be proved, not assumed.
