---
name: mcp-review
description: Review MCP server configuration (.mcp.json, settings mcpServers, claude mcp list) for supply-chain and secret risk without running anything. Flags unpinned npx and uvx packages, latest tags, remote servers without auth, tokens written inline, broad filesystem roots, and servers nobody uses. Use before adding an MCP server, when reviewing a repo's .mcp.json, when someone asks "is this MCP safe", or during a security pass.
---

# mcp-review

Static review. Never start a server, never run `npx` or `uvx` to "check" a package.

## Find the config

- Repo: `.mcp.json`, `.claude/settings.json` (`mcpServers`).
- User-level config holds personal tokens. Do not read it yourself: ask the person to run `claude mcp list` (names and targets only) and paste the output, with any secrets removed.

## Check every server

| Check | Flag when |
|---|---|
| Pinned | `npx pkg`, `npx pkg@latest`, `uvx pkg` with no version. Want `npx -y pkg@1.4.2`. |
| Source | Package name looks like a typo of a known one, or a personal scope you do not recognize. |
| Secrets | Tokens or keys written in `args` or `env` in a committed file. Want an environment variable reference instead, such as `YOUR_API_KEY` set outside the repo. |
| Transport | Remote `http` or `sse` server with no auth header, or plain `http://` to a non-local host. |
| Scope | Filesystem server rooted at `~` or `/`. Database server with a write user when reads are enough. |
| Use | Server not used in the last month. Fewer servers means less context and less risk. |

To check a version exists without running it: `npm view <pkg> version time --json` or `pip index versions <pkg>`.

## Report

```
Servers: <n> (<repo n>, <user n>)
Fix now:
- <server>: <flag> -> <fix, e.g. pin to x.y.z, move token to env>
Review:
- <server>: <flag>
OK: <servers>
```

Offer the exact edits. Change config only on a yes.
