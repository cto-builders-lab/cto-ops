---
name: api-contract
description: Keep one machine-readable API contract (OpenAPI for HTTP, AsyncAPI for events, Protobuf for gRPC) as the source of truth between a backend and its clients, generate client types from it, and check the server against it. Use when adding or changing an endpoint used by more than one client (web, mobile, partner, MCP), when clients and server drift, when someone asks for API docs, typed clients, breaking change checks or "contract first".
---

# api-contract

One contract file decides the shape of the API. Code on both sides follows it.

## Where the contract lives

- HTTP: `api/openapi.yaml` (OpenAPI 3.1). Events: `api/asyncapi.yaml`. gRPC: `proto/`.
- If the repo already keeps a contract elsewhere, use that path. Never keep two.
- If the team edits contracts in an API design tool, the exported file in the repo is still the source of truth.

## Changing the API

1. **Edit the contract first.** Paths, schemas, error shapes, auth, examples.
2. **Classify the change.**
   - Safe: new endpoint, new optional field, new enum value the clients ignore.
   - Breaking: removed or renamed field, type change, new required field, changed status code, tighter validation.
3. **Breaking change?** Version it (`/v2`, or a new field next to the old one), keep the old shape through a stated window, and list every client that must move.
4. **Generate types** with the generator the repo already uses for each client language. Common choices: openapi-typescript for TypeScript, OpenAPI Generator with the dart-dio target for Dart and Flutter, oapi-codegen for Go.
   Pin the generator version in the repo. Commit the generated files or generate in the build, never both.
5. **Implement the server** to match.
6. **Verify the server against the contract** with real requests (schema validation in tests, or a contract test tool the repo already uses).
7. **Update clients** and run their tests.

## Rules

- Errors have one shape everywhere: `{ "error": { "code": "string", "message": "string" } }` unless the contract already defines another.
- Money is integer minor units with a currency code. Times are ISO 8601 with offset.
- Every endpoint names its auth. Public endpoints say so.
- Examples in the contract are real enough to test with, and contain no real personal data.

## Report

```
Contract: <file>
Change: safe | breaking
Clients affected: <web, android, ios, partner, ...>
Generated: <files>
Server verified: <test that proves it>
Migration window: <for breaking changes>
```
