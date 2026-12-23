# Skeleton of the ticket folders

One skeleton for all tickets. The ticket type only decides **which** files exist and in what order. The numbering rules, the folders and `README.md` are the same in all.

**Existing ticket folders keep their current names, never renamed.** The English names below are for new tickets. A new file in an existing folder follows the language and numbering already used there.

## Numbering rule

1. Each type has a **fixed order** of files (tables below).
2. A file's number is its **position among the files that exist**, in the type's order. No gaps: if the ticket has no `access`, the next file takes the number it would have had.
3. Topic files (`questions`, `security`, `table-mapping`…) take the following numbers, in reading order. The name says which question they answer.
4. The name is always `NN-<name>.md`, lowercase, with hyphens. The skeleton names are in English even when the content is in another language.
5. When a file is added or removed in the middle, renumber and fix the links (`grep` for the old name in the whole folder, in other ticket folders and in memory).

## Common to all types

| Item | What it is |
|---|---|
| `README.md` | The index and the status. See `templates/README.md`. First to be read, last to be written |
| `REPORT.md` | Only when there is a published report. Identical, word for word, to the artifact and to Confluence. The `report*.html` versions generated from it sit beside it and are not edited |
| `evidence/` | Raw, dated collections: `YYYY-MM-DD-<what-it-is>.<ext>`. Logs, CSV, SQL output, dumps, PDFs and supporting images go here. They never stay at the root |
| `scripts/` | Scripts (`.sh`, `.py`, `.sql`, `.patch`) made to be run or applied |
| `logs/`, `details/` | Optional. `logs/`: run logs of scripts that write them there. `details/`: one file per point of a document that would get too big |

Exception to `scripts/`: a script that reads or writes neighbours by the path of its own folder (`SCRIPT_DIR/logs`, `SCRIPT_DIR/gaps`) stays at the root with those folders, until it is rewritten.

## The folder name

`<ticket-id-in-lowercase>-<verb>-<target>[-<topic>]`, with the verb from the ticket title (`abc-<n>-document-<host>`). It lives in `~/work/tickets/<project>/`.

## `evidence/`

| Rule | How |
|---|---|
| Name | `YYYY-MM-DD-<what-it-is>.<txt\|tsv\|md>`; the date is the collection date. With several machines, the host after the date |
| Raw | The output as it came. Not summarised or edited afterwards |
| Corrections | New file with a suffix (`-b`, `-c`); the old one stays |
| Sets | A dated subfolder only for a snapshot of several pieces taken at the same moment |
| No secrets | Collect by allow list (see writing rules). Whatever slips through is replaced by `<redacted>` before the proof is read |

## `scripts/`

| Rule | How |
|---|---|
| Name | `pN-<what-it-does>.sh`, with `N` in the order it ran; writes to `evidence/YYYY-MM-DD-<name>.txt` |
| Scripts that write on the host | First a `-dry` version that only shows what it would do, then the real one, only with an explicit order |
| Before running | Read the script, even yesterday's |
| Secrets | A script that shows configuration, variables or records extracts by allow list |

## What does not go in the folder

- Database dumps: they go where the ticket says. The folder only keeps the name, size and `sha256` of each, in `execution`.
- Credentials, including temporary ones: they live in the secrets manager.
- Quotes from Teams, email or chat.
- Copies of the report besides `REPORT.md`: the HTML generated from it is not edited by hand, and there is only one.

Analysis that is not about the ticket's target (comparing with an earlier survey, security of the whole network) goes in a topic file, numbered after the type's files. It does not go in the report. Scope questions go to `01-request`; the blocking ones go to *What blocks* in `README.md`; those no command answers stay in a `questions` topic file.

## Type A — *Document .N* (document a machine)

Type file: `../types/document-machine.md`.

| Order | File | Answers |
|---|---|---|
| 1 | `request` | What the ticket and comments ask for; scope ambiguities |
| 2 | `known-facts` | What the machine is: what the documents say, next to what was measured |
| 3 | `access` | Account, key, network, sudo; what the access changed on the host |
| 4 | `inventory` | The passes run; what was left to measure |
| 5 | `dependencies` | **Who depends on the machine**, what it depends on, how it was found |
| 6 | `destination` | The possible ways out, without choosing |
| 7 | `deliverable` | The Confluence page: title, parent, template, acceptance |
| 8 | `anomalies` | Findings, facts only, each with its `evidence/` file |
| 9 | `plan` | Steps with their status |
| 10+ | topics | `questions` (what no command answers), `security`, `earlier-survey-vs-measured`, `starting-point`, `how-it-was-done` |

## Type B — *Delete*, *Turn off*, *Migrate*

Type file: `../types/change-machine.md`.

A ticket that has no `plan`, `access` or `blockers` drops that file and the following ones move up a number.

| Order | File | Answers |
|---|---|---|
| 1 | `request` | What the ticket asks for |
| 2 | `what-to-delete`, `what-to-turn-off` or `what-to-migrate` | Record per item: what the ticket names, what stays, conflicts between sources |
| 3 | `access` | How to reach the hosts and the DB; what is missing |
| 4 | `dependencies` | Who connects to the target and who receives the output; repos; crons |
| 5 | `plan` | Steps, each with its status |
| 6 | `blockers` | What prevents the next step and how it was solved |
| 7 | `execution` | What was done, with proof; what went wrong |
| 8+ | topics | `questions`, `context-<topic>` |

## Type C — development (fix, feature, refactor, investigation)

Type file: `../types/code.md`.

| Order | File | Answers |
|---|---|---|
| 1 | `request` | What was asked; the specification |
| 2 | `known-facts` | The context: the concepts, the current state of the system |
| 3 | `solution` | What was decided or built and why |
| 4 | `plan` | Steps still to do, decisions to take |
| 5 | `execution` | How it is run, how it is investigated, what was run |
| 6 | `validation` | The result of comparisons and tests; how to repeat each measurement |
| 7 | `status` | The current state in a table, updated in place; what is handed to whoever picks this up |
| 8+ | topics | `review`, `table-mapping`, `<name>-api`, `study-<topic>`… |

## Type D — data flow (export or import X to Y)

Type file: `../types/code.md`.

| Order | File | Answers |
|---|---|---|
| 1 | `request` | What was asked, and the ticket's errors |
| 2 | `source` | Where the data comes from: host, database, table, columns, filters, volumes |
| 3 | `ids` | The identifier spaces and the tables linking them |
| 4 | `processing` | What is done to the data, step by step |
| 5 | `destination` | Where it ends up: table, columns, key, upsert |
| 6 | `execution` | Job, cron, window, backfill, measured memory |
| 7 | `validation` | Validation queries and reference numbers |
| 8 | `deliverable` | The page to publish |

A ticket that gathers project context uses type C and puts the context, the API, the databases and the infrastructure in topic files.

## Type E — backfill (copy data from one DB to another)

Type file: `../types/copy-data.md`.

| Order | File | Answers |
|---|---|---|
| 1 | `request` | What the ticket asks for |
| 2 | `source` | DB, table, who writes, counts and ranges on the source side |
| 3 | `ids` | The entities (e.g. accounts, stores, sensors) and how source identifiers map to destination ones |
| 4 | `destination` | DB, table, who writes, counts, what is missing and what differs (units, time zone, duplicates) |
| 5 | `execution` | Dry-run, batches written, numbers, what went wrong |
| 6 | `validation` | Final counts and how to repeat each measurement |
| 7 | `decisions` | Rules decided by the user (source of truth, corrections, window), numbered |

Scripts go in `scripts/`, collections and files of inserted rows in `evidence/`.

## Child-ticket subfolders

A ticket validated inside another's folder keeps its own skeleton and the parent folder's `README.md` lists it in one line.
