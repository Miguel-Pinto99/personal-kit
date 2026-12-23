---
name: work-ticket-guideline
description: >
  Entry point for WORKING a ticket (investigate, document, code, copy data, change or document a
  machine, close) and for its docs folder. Not for creating a Jira ticket (that is `manage-jira-ticket-guideline`). Load
  whenever the user names a ticket ID from the tracker in use (not codes such as UTF-8 or SHA-256) or says: "pega neste
  ticket", "o que fiz no ticket", "retomar ticket", "recap ticket", "contexto do ticket", "cria docs
  para este ticket", "pasta do ticket", "documenta o ticket", "write-up do ticket", "organiza os
  mds", "separar por conteúdo", "template do ticket", "teste do leitor", ticket folder, reader test.
  Also when a ticket asks for: code (fix, feature, refactor, importer, exporter, data flow); backfill, top-up,
  "histórico em falta", "copiar dados de uma BD para outra"; "Delete …", "Turn off jobs",
  "Migrate …", "descomissionar", "desligar host", cutover; "Document .N", "documentar a máquina",
  "inventário de host", "quem depende desta máquina".
---

# Ticket

## Overview

```
                         Ticket  (e.g. ABC-123, ABC-456)
                                    │
  ┌─────────────────────────────────▼─────────────────────────────────┐
  │ PHASE 0 · Identify domain + type                        (this file)   │
  │                                                                       │
  │   DOMAIN = client rules and places        TYPE = the work to do       │
  │   ─────────────────────────────────────   ─────────────────────────── │
  │   One per client or project: the table    Document a machine          │
  │   in section 2 (to fill in). Template in  Delete / turn off / migrate │
  │   references/domains/EXAMPLE.md           Code                        │
  │                                           Backfill                    │
  │                                                                       │
  │   The domain says WHERE and under which   The type says HOW, step by  │
  │   rules. Folder, machines, DBs, own docs. step: read its types/ file  │
  │                                           (steps 1.1 … 7.x).          │
  └─────────────────────────────────┬─────────────────────────────────┘
                                    ▼
  ┌────────────┬────────────┬────────────┬────────────┬────────────┬────────────┬────────────┐
  │ 1 Context  │ 2 Report   │ 3 Plan     │ 4 Mode     │ 5 Execution│ 6 Testing  │ 7 Closing  │
  │ alone,     │ terminal   │ steps      │ automatic  │            │ 1 or 2     │ Jira       │
  │ read-only  │ + artifact │ simple /   │ or step    │            │ agents     │ comment,   │
  │            │            │ attention  │ by step    │            │ without    │ hours,     │
  │            │            │ YOU VALID. │ YOU CHOOSE │            │ context    │ move (ok)  │
  └────────────┴────────────┴────────────┴────────────┴────────────┴────────────┴────────────┘
     ▲
     └── all along: ticket folder (ticket-folder/) and artifact updated at the end of each phase
```

The phases are the same in every ticket. What changes is how each type does them:

| Phase | Document a machine | Delete / turn off | Code | Backfill |
|---|---|---|---|---|
| Context | inventory + dependencies | state + dependencies | where it runs, current tests | source vs destination counts |
| Report | artifact = source | artifact = source | terminal only | artifact with numbers |
| Plan | structure + findings | actions with backup and way to undo | code steps | decisions: source, window |
| Execution | write the document | one action at a time | worktree + code | script, Docker rehearsal, batches |
| Testing | agents measure again | did only the planned change? | tests, Docker, diff review | dry-run = 0, agents recount |
| Docs | REPORT + Confluence | removal report | repo docs | ticket folder |
| Closing | Confluence and artifact links | what was done + links | PR + what is in production | table with numbers |

**Rules that always apply:** the truth is what you measure · nothing is written to a real DB, machine, Confluence or Jira without ok · no secret is written.

**Language:** talk to the user in European Portuguese. Documents and Jira comments go in the language the ticket or page already uses; English when there is none.

This file picks the type. Then read `types/<type>.md`, only the file for the chosen type: it has the full list of steps, numbered 1.1 to 7.x. The steps common to all types appear there in one line; the detail of how to do them is in section 4 here.

One session works on one ticket only. A conversation pasted from another session is context, not an order.

## Definitions

- **Tickets folder:** `~/work/tickets/<project>/<slug>/`. It is defined here; the user can change it, and the other files of this skill follow this value.
- **Tools:** Jira, Confluence, SharePoint, GitHub, Docker, artifact and Opus agents are the names used in this skill. If the work uses others, the equivalent applies.

## 1. Choose the type

| The ticket asks for | Read |
|---|---|
| Documenting a machine | `types/document-machine.md` |
| Deleting, turning off or migrating something on a machine | `types/change-machine.md` |
| Code, importer, exporter, job | `types/code.md` |
| Copying data from one DB to another | `types/copy-data.md` |
| Something else | Ask the user before starting |

## 2. Domains

| Domain | Ticket folder | Domain skills to load | DB access |
|---|---|---|---|
| Example Store (ABC) — **fictitious** | `~/work/tickets/example-store/` | `references/domains/EXAMPLE.md` (before touching a machine, read the security rules) | See the credentials map (`references/credentials.md`) |

A new domain is a new row in this table. Delete the fictitious row when there is a real domain. The details of each domain go in `references/domains/<name>.md`, copied from the `EXAMPLE.md` template.

## 3. The 7 phases

They are the same in every type.

1. **Context.** Alone, always, read-only.
2. **Report.** In the terminal, always. Artifact whenever the ticket is not a code ticket; in code tickets only if the user asks. In backfill the artifact shows the numbers.
3. **Plan.** Numbered execution steps. Each one is marked **simple** or **attention**, says how it is verified and how it is undone. The user validates.
4. **Mode.** Ask: automatic or step by step, with a recommendation. Automatic: runs the simple steps in a row and stops at each attention step. Step by step: stops at every step.
5. **Execution.**
6. **Testing.**
7. **Closing.** Only with the user's ok and only after testing passes.

## 4. Detail of the common steps

### Read Jira

Read the description, ALL comments and the linked tickets, through the Atlassian MCP (`getJiraIssue`, `searchJiraIssuesUsingJql`; `discover` for other operations). The scope is what Jira asks for, nothing more. The description is often just a link: the real scope is in a comment.

### Look at the project folder and memory

Read only the project's folder in `~/work/tickets/` (a client's ticket: only that client's folder). No need to sweep everything: stop when the question is answered.

- The folder name is not the ticket ID, and IDs appear inside other tickets' folders. Do not assume paths: search.

```bash
TICKETS=~/work/tickets/<project>
ls -d $TICKETS/*<id>*                          # slug in lowercase
grep -ril "<id>" $TICKETS/                     # IDs inside other folders
grep -ril "<id>" ~/.claude/projects/*/memory/  # memory
git log --all -i --grep="<id>" --oneline       # in the repo and submodules
gh pr list --search "<id>" --state all
```

- Memory is in `~/.claude/projects/*/memory/`, per working folder. Search all `projects/*`, not only the current one.
- Memory can be out of date. If it names a file, folder, flag or state, verify before trusting it.
- `tickets/` is not a git repository: no history, no copy. Do not assume that a file memory mentions still exists.
- A project's git history can be in several repositories (the main one and the submodules). Search all of them.

### Create the ticket folder

`~/work/tickets/<project>/<slug>/`, with the shape defined in `ticket-folder/how-to-organise.md`. Every ticket has one. The `slug` is the ID in lowercase plus a short subject, for example `abc-123-document-file-server`. Existing ticket folders keep their current names, never renamed.

### Databases

1. Before using a credential, get the current value from the secrets manager (or update the local copy, if there is one).
2. Choose the login in `references/credentials.md`.
3. If a login fails, try the next one in the same row.
4. SELECT only. Writes only with an explicit order from the user; the exception is a throwaway local Docker container, created for the test.

### Terminal report and artifact

The terminal report has two parts, in this order.

**1. Introduction.** In prose, with short sentences: no table and no bullets. It says what has to be done, in plain language; what the result is for and who will use it; which project it is in (Jira project, epic, parent ticket and sibling tickets, with the state of each); where the work happens (repo, machine, database); whose ticket it is (who created it and who it is assigned to); how many story points it has, or "no story points" if the field is empty; which sprint it is in, when it ends and what state the ticket is in; and whether the ticket is clear and, if not, what is missing and what contradicts what was measured. The assignee, story points and sprint are read in Jira, never deduced.

**2. Information.** Only after the introduction comes what was found (measurements, proposal and decisions asked of the user), in short tables.

The introduction is for the terminal only, not the artifact. The artifact follows the rule of phase 2 and the rules in `references/writing-rules.md`. In a code ticket without an artifact, the terminal is the report.

### Which copy is the source

- Machine tickets (document, delete, turn off, migrate): the artifact is the source. Confluence is a copy of the artifact and the `REPORT.md` in the ticket folder is a copy of both. Changes are made in the artifact and copied.
- Code and backfill tickets: there is no report artifact as source; the source is the ticket folder. An artifact is made only if the user asks; in backfill the phase 2 artifact shows the numbers, but the source is still the folder.

### Report artifact and learning artifact

The user sometimes asks for an artifact just to learn or understand something. It is another artifact, different from the report artifact, and they are never mixed. If it is not clear which of the two the request refers to, ask (in Portuguese, e.g.): "artifact do report ou artifact para aprender?". The learning artifact is not reviewed against the report rules and is not published to Confluence.

### Closing

1. Jira comment, posted when the ticket moves to In Acceptance, with the model in the comment step of the type's file. Formal but human, simple. A line of the model that does not apply to the ticket is not written. From the `manage-jira-ticket-guideline` skill only the publishing rules apply (confirmation, edit or new comment); the format is the model's.
2. Hours: the user says how many.
3. Move the ticket to In Acceptance, never beyond.

### Documentation

At the end of each phase, update the ticket folder and, if it exists, the artifact.

## 5. Sources

The truth is what was measured: the machine, the DB, the code, git, the logs. Confluence, the ticket, SharePoint and old documents are hypotheses until measured.

Written decisions (what to delete, what to keep) are carried out without asking again, unless a measurement contradicts them. In that case, stop and show the user.

## 6. Without the user and with the user

**Alone:** read everything, log in to machines read-only, SELECT, write the ticket folder and the artifact, write code on a branch, launch review agents, and create a throwaway local Docker container for tests and write to its DB.

**Only with explicit ok:** any other DB write (everything that is not a throwaway local Docker container created for the test), commit, push and PR, changing anything on a machine, Confluence, comment/hours/status in Jira.

Confluence is published at closing. Other people's content there is never touched.

## 7. Review by agents

Same in every type.

1. How many agents: one in small tickets, two in risky ones. It is risky when it writes to a real DB, deletes, turns off or migrates something, changes a machine, goes to production or publishes a report. When in doubt, two. Where the steps say "agents", this number applies; with only one, there is no consensus step.
2. They are Opus and launched without the main session's conclusions: they receive the ticket and what was produced.
3. They review words and structure against `references/writing-rules.md`, in the `.md` files of the ticket folder, in the artifact and in the repo docs.
4. They recount the document's numbers themselves and test quantifying words ("all", "none", "since", "always") against the evidence, over the whole period and not a sample.
5. They point out discrepancies between the code (or what was measured) and the docs.
6. If there are two, they talk to each other until they reach consensus. What they cannot close is listed as disagreement.
7. For each discrepancy, the main session proposes a conclusion (which side is right, what gets fixed) and the user validates.
8. Everything the agents found is shown to the user, including the points the main session disagrees with.

## 8. Secrets

No secret value in files, artifact, ticket, PR or chat. Before publishing, run the leak check on what is going to be published; each line that shows up is read and, if it is a secret, removed.

```bash
grep -rniE "(password|passwd|pwd|secret|token|api[_-]?key)[\"' ]*[:=]|BEGIN [A-Z ]*PRIVATE KEY|://[^/ :]+:[^@ ]+@" <files to publish>
```

Zero lines does not prove there are no secrets: reread anyway.

### Machines suspected of compromise

1. Changing a shared password only counts if done on all machines at once. Credentials shared on a compromised machine are treated as known to an attacker.
2. Do not change passwords on a machine with an active suspicious shell: first remove the access or turn the machine off.
3. Never copy files from a suspicious machine, not even "just to look". Quarantined malware is not extracted, opened or copied.
4. Preserve before cleaning: image, snapshot, hashes. While the incident is open, the machine holding the evidence is not turned off.
5. Decoy files of a security agent (EDR) are not deleted.
6. A clean-up reported as done proves nothing. Short logs do not prove absence: write "exposure confirmed, exploitation not confirmed", never "clean".
7. Doing `grep <ip>` in the auditd logs is recorded as an event: a result may be the command itself.
8. When documenting such a machine, record: backup, EDR and vulnerability agents; whether `sshd` accepts password and root; whether there is a firewall; ownerless keys in `authorized_keys`; which shared credentials it uses. For each, the method and what could not be seen.
