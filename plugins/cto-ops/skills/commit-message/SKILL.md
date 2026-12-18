---
name: commit-message
description: Write a clean commit message from the staged diff, in a human voice, with a Conventional Commits type and scope, and check it before committing. Never adds AI attribution. Use when committing, when someone asks for a commit message, to review or fix a commit message, or to split a mixed diff into separate commits.
---

# commit-message

## Read the diff

Read the staged changes: first the list of files with their line counts, then the full staged diff.

If nothing is staged, say so and show the short working tree status. Do not stage files on your own.

If the staged diff mixes unrelated changes (a fix and a refactor, two features), propose separate commits with the file list for each.

## Write the message

```
<type>(<scope>): <what changed, imperative, under 72 characters>

<why it changed and anything a reviewer must know. Wrap at 72.>

<optional: Refs #123, BREAKING CHANGE: ...>
```

- **type:** feat, fix, refactor, perf, test, docs, build, ci, chore, revert.
- **scope:** the module or area, as the repo already names it (the subjects of the last 30 commits show the habit). Leave it out if the repo does not use scopes.
- Subject says what changed. Body says why. No filler like "various fixes" or "update files".
- A breaking change gets `!` after the type and a `BREAKING CHANGE:` line.

## Never

- No `Co-Authored-By` line for an AI tool, no "Generated with", no tool name as author.
- No secrets, tokens, customer names or personal data in the message.

## Check before committing

- Subject under 72 characters, no trailing period.
- Type is from the list above.
- Body explains why, not only what.
- No attribution lines.

Show the message and commit only when the person says yes.
