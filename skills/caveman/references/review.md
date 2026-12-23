# Terse code review comments

One line per finding: location, problem, fix.

**Format:** `L<line>: <problem>. <fix>.` — `<file>:L<line>: ...` for multi-file diffs.

**Severity prefix (optional, when mixed):**
- `🔴 bug:` broken behavior, will cause incident
- `🟡 risk:` works but fragile (race, missing null check, swallowed error)
- `🔵 nit:` style, naming, micro-optim. Author can ignore
- `❓ q:` genuine question, not a suggestion

**Drop:** "I noticed that...", "You might want to consider...", hedging (if unsure use `q:`), restating what the line does, per-comment praise (say it once at the top).

**Keep:** exact line numbers, exact symbol names in backticks, a concrete fix, the why when the fix is not obvious.

```
L42: 🔴 bug: user can be null after .find(). Add guard before .email.
L88-140: 🔵 nit: 50-line fn does 4 things. Extract validate/normalize/persist.
L23: 🟡 risk: no retry on 429. Wrap in withBackoff(3).
```

Write a normal paragraph for security findings, architectural disagreements and authors new to the code; then resume terse.

Comments only: do not write the fix, approve, request changes or run linters.
