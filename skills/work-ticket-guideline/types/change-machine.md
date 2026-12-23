# Delete, turn off or migrate on a machine

Common steps (Jira, folder, DBs, report, closing, review by agents): `../SKILL.md`. Also read `../references/removal.md` (order of the removal steps and shape of the report) and, if the domain has security rules, its file in `../references/domains/` (see also `../SKILL.md`, section 8).

## 1. Context (alone)

1.1 Read Jira.
1.2 Look at the project folder in `~/work/tickets/` and memory, including the machine's document.
1.3 Create the ticket folder (`../ticket-folder/how-to-organise.md`).
1.4 Read the written decisions about what to delete, turn off or keep. What the ticket and the host page name is carried out, whether it is alive or stopped; if a measurement contradicts it, stop and show the user.
1.5 Confirm access: right VPN, the machine answers.
1.6 Measure the current state of each thing to change: is it running? when did it last run?
1.7 Look for dependencies of each thing: mentions in repos and other machines, who reads it. Dependency table: `../references/removal.md`.
1.8 Check in the DBs whether anyone still reads or writes (secrets manager; `../references/credentials.md`).
1.9 Check whether there is a backup of what is going to be deleted, and where.
1.10 Save what was measured in the ticket folder.

## 2. Report

2.1 Terminal: first the introduction (`../SKILL.md`, Terminal report and artifact), then the table with each thing, state, dependencies and impact.
2.2 Create the artifact (the source, as in machine tickets; see `../SKILL.md`).

## 3. Plan

3.1 Numbered actions, each with the attention mark, the verification and the way to undo. For DBs and crons, the order is in `../references/removal.md`.
3.2 Wait for validation.

## 4. Mode

4.1 Ask: automatic or step by step. Recommend step by step by default.

## 5. Execution

5.1 Back up (DBs: verified, restorable dump; crontab: copy before each edit).
5.2 Run one action at a time, with the ticket mark. Turn off the writers first, then delete.
5.3 Verify the state after each action.
5.4 Update the ticket folder and the artifact with what was done.

## 6. Testing

6.1 Opus agents confirm on the machine that only what the plan said changed.
6.2 Confirm that the dependents still work: read the logs of each program in the dependency table since the time of the action.
6.3 Opus agents review words and structure, in the folder's `.md` files and in the artifact, and point out discrepancies with the machine.
6.4 The agents talk to each other until consensus.
6.5 Propose a conclusion for each discrepancy; the user validates.

## 7. Closing (with ok)

7.1 Update the machine's page on Confluence with the removal report (shape in `../references/removal.md`).
7.2 Jira comment with this model (rule in `../SKILL.md`, Closing):

```
<Deleted/Turned off> <N things> on .<N>.
Copy kept in <place>.

Confluence: <link>
Artifact: <link>
```

7.3 Hours.
7.4 Move the ticket.

## Rules

- An order for one machine or action does not apply to the next.
- Never comment out with `#` in incron files: it breaks the whole daemon. Disable with a non-existent path prefix.
- Cron lines are commented out with a mark that names the ticket, and a copy of the crontab is saved first.
