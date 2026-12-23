# Removal: order of steps and shape of the report

Detail of steps 1.7, 5.x and 7.x of `../types/change-machine.md` for "Delete …" and "Turn off …" tickets.

## Scope

The ticket and the host page decide the scope, not the state of the process. What is named there is deleted, whether it is alive, stopped or failing. A new dependency that shows up is reported to the user before deleting; do not solve it on your own.

Documenting is not executing: "delete" said while documenting means "write it in the plan". Every step that deletes, stops or turns off needs an explicit order for that step.

## Dependencies before deleting (step 1.7)

Map what depends on each resource (DB, schema, table, account, folder, service, job, machine):

1. Search for all mentions, not only use: the organisation's GitHub (name, IP, machine name, account name), code and configuration of all machines, container environment variables, crontabs and incrontabs of all users, Confluence. Code nobody uses can break the program it is in.
2. For each mention: which machine, which mechanism (cron, incron, timer, container, supervisor), whether it is active, last successful run.
3. What happens if the resource disappears: only the part that uses it stops, or the whole program, and who depends on it to the end of the chain.
4. The recommendation to delete carries this table. Without it filled in, the recommendation is "delete after mapping the dependencies".

| Resource | Mentioned in | Where it runs | Last success | If it disappears | What to change first |
|---|---|---|---|---|---|

After deleting, read the logs of each program in the table since the time of the deletion.

## Order of steps (DBs and crons)

Each step with proof in `evidence/`.

| # | Step | Why |
|---|---|---|
| 1 | Who writes and who reads each DB | The writers may be on another machine or account |
| 2 | Dump of each DB, verified (tables and rows equal), stored where the ticket says, with size and `sha256` equal to the local ones | The dump must be restorable, not just exist |
| 3 | Copy of the crontab before each edit; delete line by line | Without a copy, a mistake cannot be undone |
| 4 | Turn off the writers | Otherwise the DB is written again after the dump |
| 5 | Second dump, only of the DBs written after the first | The first is already out of date |
| 6 | Pre-check: zero open sessions, nothing written after the dump | Last point where you can stop without losing anything |
| 7 | `DROP DATABASE` | |
| 8 | Verify that what stays is intact (DBs out of scope, crons that stay) | A mistake in step 7 shows up here |

The decision can change after the `DROP`: the dump must restore in minutes. That is why step 2 verifies the dump and not only the file.

## Removal report (steps 2.1 and 7.1)

Shorter than the documentation one: only this.

```markdown
# <ID> · <what was removed> from .N

| Removed | Not removed |
|---|---|
| <process or DB>: <what was deleted> | <what the ticket says to keep> |

Backups: <where they are>, one file per database.
```

- "Not removed" is only what the ticket names, not what was discovered or orders given by word of mouth.
- Empty cells get `—`.
- It goes at the end of the host page, as an addendum, in the page's language.
- Out of the report: message quotes, crontab, PIDs, SQL, times, who approved, credentials. They stay in `execution` and in `evidence/`.
