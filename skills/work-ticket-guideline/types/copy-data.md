# Backfill

Common steps (Jira, folder, DBs, report, closing, review by agents): `../SKILL.md`.

## 1. Context (alone)

1.1 Read Jira.
1.2 Look at the project folder and memory.
1.3 Create the ticket folder (`../ticket-folder/how-to-organise.md`).
1.4 Look on GitHub at the importer and the backfill scripts that already exist.
1.5 Get read credentials from the secrets manager, following `../references/credentials.md`; if one fails, try another.
1.6 Identify source and destination: DB, table, who writes there today.
1.7 Take the list of entities (e.g. accounts, stores, sensors) from the source, never from a fixed list.
1.8 Count rows, minimum and maximum on both sides.
1.9 List what is missing and what differs (units, time zone, duplicates).
1.10 Check whether the new importer already writes to the destination.
1.11 Save what was measured in the ticket folder.

## 2. Report

2.1 Terminal, starting with the introduction (`../SKILL.md`, Terminal report and artifact).
2.2 Create the artifact with the numbers. The source is still the ticket folder.

## 3. Plan

3.1 Execution steps, each marked simple or attention, with verification and way to undo.
3.2 Wait for validation and the user's decisions (source of truth, corrections, window).

## 4. Mode

4.1 Ask: automatic or step by step.

## 5. Execution

5.1 Write the local script, in `scripts/` of the ticket folder.
5.2 Rehearse in local Docker with a sample. Creating the throwaway container and writing to its DB is done without asking.
5.3 Opus agents review the script.
5.4 Real dry-run with counts.
5.5 Batched write to the destination DB, with the user's explicit ok.
5.6 Update the ticket folder and the artifact with the numbers.

## 6. Testing

6.1 A new dry-run must give 0.
6.2 Opus agents count source and destination again with their own queries.
6.3 Opus agents review words and structure, in the folder's `.md` files and in the artifact.
6.4 The agents point out discrepancies between the script, the measured numbers and the docs.
6.5 The agents talk to each other until consensus.
6.6 Propose a conclusion for each discrepancy; the user validates.

## 7. Closing (with ok)

7.1 Jira comment with this model (rule in `../SKILL.md`, Closing):

```
|  |  |
| --- | --- |
| Data on .<destination> | complete up to <date time> UTC |
| Old importer (.<N>) | turned off on <date> at <time> UTC |
| Readings up to <date time> UTC | old (.<source>): <N> · .<destination>: <N> of the same (<N> missing) |
| Readings after <date time> UTC | new importer: <N> on .<destination> (up to <date time>) |
| Entities with missing data | <entity — period> · or "none" |

Detail: [Confluence, section <N>](<link>) · [Artifact](<link>)
```

7.2 Hours.
7.3 Move the ticket.

## Rules

- A backfill is a direct copy with a local script: no PR, no scheduled job.
- The write login is different from the read login.
- Passwords come from the secrets manager or from the environment, never from a file.
- Only the throwaway local Docker container is written without asking; any other DB needs explicit ok.
- If the DB refuses large transactions, write in smaller batches.
