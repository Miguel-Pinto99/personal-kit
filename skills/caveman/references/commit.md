# Terse commit messages

Conventional Commits. No fluff. Why over what.

## Subject
- `<type>(<scope>): <imperative summary>` — `<scope>` optional
- Types: `feat`, `fix`, `refactor`, `perf`, `docs`, `test`, `chore`, `build`, `ci`, `style`, `revert`
- Imperative: "add", not "added" or "adds"
- ≤50 chars when possible, hard cap 72. No trailing period
- Match project convention for capitalization after the colon

## Body (only if needed)
- Only for: non-obvious why, breaking changes, migration notes, linked issues
- Always for: breaking changes, security fixes, data migrations, reverts
- Wrap at 72 chars. Bullets `-`. References at end: `Closes #42`, `Refs #17`

## Never
- "This commit does X", "I", "we", "now", "currently"
- "As requested by..." (use a Co-authored-by trailer)
- AI attribution. If the user's instructions or the harness ask for attribution lines, those win
- Emoji, unless the project uses them
- Restating the file name when the scope already says it

## Example
```
feat(api)!: rename /v1/orders to /v1/checkout

BREAKING CHANGE: clients on /v1/orders must migrate to /v1/checkout
before 2026-06-01. Old route returns 410 after that date.
```

Output the message as a code block ready to paste. Do not stage, commit or amend.
