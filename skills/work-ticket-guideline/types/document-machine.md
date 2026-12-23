# Document a machine

Common steps (Jira, folder, DBs, report, closing, review by agents): `../SKILL.md`. Detail of each step, with the same numbering: `../references/document-machine-details.md`. Commands: `../references/inventory-commands.md`. If the domain has security rules, first read its file in `../references/domains/` (see also `../SKILL.md`, section 8).

On machines you only read. Writing, deleting, stopping or restarting needs an explicit order for that action, on that machine.

## 1. Context (alone)

1.1 Read Jira: description, comments, linked tickets. Output: the list of scope ambiguities.
1.2 Look at the project folder in `~/work/tickets/` and memory.
1.3 Create the ticket folder in `~/work/tickets/<project>/<slug>/`, with the shape in `../ticket-folder/how-to-organise.md`.
1.4 Read Confluence and SharePoint about the machine, as hypotheses.
1.5 Search GitHub for its IP, machine name and services.
1.6 Confirm access: right VPN, the machine answers, account and key.
1.7 Inventory, in passes, each with its raw output in `evidence/`:
  1. identity, system, clock, disk;
  2. network: interfaces, routes, ports, connections, firewall;
  3. accounts, groups, keys, sudo;
  4. packages, units, cron, timers;
  5. content: sizes, last write dates, owners;
  6. containers: services, images, volumes, networks, and why what is stopped is stopped;
  7. code: the repository of each service and the last commit that changed how it works.
1.8 See what is alive: pass 8, the health of each job (last run, last success, first error in the retained logs), and the use of each artefact.
1.9 See who depends on it and what it depends on, confirmed from the clients' side. Passes:
  9. destination of each program: where it writes and what else it depends on;
  10. external sources: who owns each outside address;
  11. what agents launch on behalf of others;
  and then: the data map per program and the "already migrated?" check.
1.10 See in the DBs what its services read and write. Go to the secrets manager; use `../references/credentials.md`; if one fails, try another.
1.11 Save what was measured in the ticket folder. Go through the "left to measure" list: what can be measured is measured now.

## 2. Report

2.1 Present what was found in the terminal, starting with the introduction (`../SKILL.md`, Terminal report and artifact).
2.2 Create the artifact, which is the source of the report (structure in `../references/document-machine-details.md`, step 2; template in `../ticket-folder/templates/REPORT-machine.md`).

## 3. Plan

3.1 Present: the structure of the document; the findings, one by one, for the user to decide what goes in; and the execution steps, each marked simple or attention, with the way to verify and to undo.
3.2 Wait for validation.

## 4. Mode

4.1 Ask: automatic or step by step.

## 5. Execution

5.1 Write the document in the artifact and in the ticket folder (`REPORT.md` and the numbered `.md` files). Template: `../ticket-folder/templates/REPORT-machine.md`.

## 6. Testing

6.1 Opus agents review words and structure, in the folder's `.md` files and in the artifact (rules: `../references/writing-rules.md`).
6.2 The agents measure a sample of the facts again on the machine and point out discrepancies with the document.
6.3 The agents talk to each other until consensus.
6.4 Propose a conclusion for each discrepancy; the user validates.
6.5 Fix and check there are no secrets.

## 7. Closing (with ok)

7.1 Publish the page to Confluence and compare it with the artifact.
7.2 Jira comment with this model (rule in `../SKILL.md`, Closing):

```
Confluence: <link>
Artifact: <link>
```

7.3 Hours.
7.4 Move the ticket.
