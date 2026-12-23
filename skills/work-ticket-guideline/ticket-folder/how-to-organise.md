# How to organise the ticket folder

How to build the documentation folder for a ticket under `~/work/tickets/<client>/<slug>/`: choosing the skeleton, splitting the markdown by content, the README contract, the tone, and the evidence rules. The ticket flow itself (phases, steps, discovery) is in `../SKILL.md`.

Ticket folders are **reference documentation**, not a journal. The Diátaxis distinction is the
one that matters here: reference *describes the system as it is now*, and is read by someone
mid-task who needs a fact fast. A chronological log is a different genre and does not belong in
the same file — it belongs in Jira comments, the Confluence page history, or git.

**The test:** if a sentence only makes sense because the reader knows what happened last
Tuesday, it does not go in. When a conclusion changes, the old one is overwritten or marked
`Superseded` with a date — never accumulated below the new one.

## 1. The skeleton

All tickets follow the same skeleton, defined in `skeletons.md`: `README.md`
(index and status) · files numbered `01-…` in the fixed order of the ticket type, without gaps ·
topic files after them · `REPORT.md` when there is a published report (copy of what is published;
not rewritten) · `evidence/` (raw, dated) · `scripts/`.

The type is chosen by what the ticket produces. The five types (A document, B delete/turn off/migrate, C development, D data flow, E backfill) and the files of each, in order, are only in `skeletons.md`.

The number is the position among the files that exist: there are never gaps. Topic files
(`questions`, `security`, `review`…) take the following numbers. One file per question, so that
a link lands on the answer. The templates are in `templates/`. Folder names, `evidence/`, `scripts/` and what does not go in the folder: `skeletons.md`. Raw files at the root (logs, CSV, SQL
output, PDF) go to `evidence/`; scripts to `scripts/`. No secret value
anywhere, `evidence/` and `scripts/` included: `[removed — see secrets manager]`.

## 2. Name files by the question they answer

Not by document type. `02-source.md` ("where the data comes from") beats `02-analysis.md`.
Number for reading order, which is the order a newcomer needs, not the order the work happened.

Keep a file under ~200 lines. Over that, either it answers two questions — split it — or it is
carrying history that should have been dropped.

## 3. The README contract

Every folder has a `README.md`. The only source for its structure is `templates/README.md`: copy it, do not describe another one. It is written last, because it indexes what exists, and its status line is updated at the end of every phase.

## 4. Tone and evidence

Write in the language the ticket or page already uses, English when there is none. Direct, short sentences. Tables for anything enumerable. Numbers carry their measurement date. Observed, assumed and undecided are kept apart; every absence says the method. Raw output goes to `evidence/`. Zero secrets. The single full list of writing rules is `../references/writing-rules.md`.

## 5. Procedure

Gathering context (Jira, Confluence, siblings, code) is phase 1 of the ticket flow: see `../SKILL.md`. Then:

1. Read two sibling folders for shape and tone before writing. Shape is copied, not invented.
2. Write the question list first; it becomes the file list. Two questions always answered together are one file.
3. README last: it indexes what exists.
4. Say what is missing.

## 6. Where it lives

`~/work/tickets/<client>/<slug>/` (defined in `../SKILL.md`, Definitions) — slug is the lowercase ticket id plus a
short subject: `abc-123-document-file-server`, `abc-456-fix-reports`. Create
`tickets/<client>/` if the client has none.

`tickets/` is **not** a git repo: no history, no remote, no backup. Treat it as volatile and
never put there the only copy of anything.

Related: `../SKILL.md` for the flow and for recovering context from an existing ticket;
`manage-jira-ticket-guideline` for posting the Jira comment that closes the loop.

## 7. Before calling it done and reader test

Checklist and reader test (5–8 questions answered from the text alone by a reader with no context) are in `../references/writing-rules.md`, section 5. In short: every file answers one question, `In three lines` stands alone, every number has a date, no secrets, gaps named.
