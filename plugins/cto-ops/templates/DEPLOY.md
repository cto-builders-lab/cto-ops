---
title: Deploy contract
type: deploy
project: <project-name>
notify: "#deployments"
tests: "npm test"
smoke: "<smoke test command, for example npm run test:smoke>"
environments:
  staging:
    branch: staging
    deploy: "<staging deploy command>"
    url: https://stg.example.com
    health: /healthz
    version: /version
    rollback: "<staging rollback command>"
  production:
    rule: promote a verified staging tag only
    deploy: "<production deploy command or release tool>"
    backup: "<command that writes a readable pre-deploy dump and prints its path>"
    url: https://example.com
    health: /healthz
    version: /version
    rollback: "<production rollback command>"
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

- Secrets live in the platform (Cloudflare, GitHub Actions, cloud environment), never in this file.
- `/version` returns the deployed commit sha so a deploy can be proved, not assumed.
