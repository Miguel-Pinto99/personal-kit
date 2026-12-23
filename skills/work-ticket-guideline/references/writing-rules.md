# Writing rules for ticket documents

A single list, for whoever writes and for a reviewer agent without context. Applies to the `.md` files of the ticket folder, the artifact, the report, the Confluence page and the repo docs. Each rule can be checked by reading only the document.

## 1. Reader and language

1. Reports for the PM use management language. Versions, paths and IPs go to `evidence/`.
2. A technical term only appears when it is the subject itself, and is explained in the same sentence.
3. Explanations in short, direct sentences, in prose. Terms are defined from the basics, without analogies.
4. No preamble (nothing like "in this document we will look at").
5. Language: the one the ticket or page already uses; English when there is none. When the document is in Portuguese: European Portuguese, no calques (estate = parque, tenant = cliente, handover = entrega, reboot = arranque; "não é medível" = não foi possível medir; "o histórico vive aqui" = o histórico está guardado aqui; "o registry da casa" = o registry interno). English technical terms stay. Agreement follows gender: "a `.N`" (a máquina).
6. Machines by short name (`.N`). Full IPs only in the header. Services by the name people use.
7. Dates to the day, without times or time zones.
8. Short labels in sheets and diagrams: one or two lines per box, no loose boxes.
9. Exception to high level: the "Reads from / Writes to" tables of a machine report name exactly machine · database · tables (or views) and the account used. That is content, not evidence. Secrets stay out (of a webhook, only the domain).

## 2. What goes in and what does not

1. Only facts and what the ticket asks for. No invented commentary, nothing added on your own initiative ("what this forces us to decide" boxes, "confidence" tables, paragraphs explaining why something matters).
2. It is reference, not a diary. No history, no meeting dates, no decision log, no people's names in artifacts. A decision is written as the target state.
3. A sentence only makes sense if the reader does not need to know what happened before. When a conclusion changes, the old one is replaced or marked `Superseded`, never piled up underneath.
4. Side analysis (criticising the plan, comparing with another source) is not a finding: it goes in its own file.
5. Decisions belong to the reader. No invented verdicts, no "to be decided", no owners, no decision columns outside the template. The template's "Decision" column stays empty until the user decides. Templates and models follow these rules: no owner columns, no people's names, no times or time zones, no dated change sections.
6. Open points: only real problems that block the goal. No clean-up tasks, no solutions inside the open point (actions go to the steps). If there are none, the section is deleted.
7. Findings are a numbered list: thing, state and decision, short. Findings and conclusions are separate lists.
8. Problem sections: prose plus points to discuss, no tables.
9. Published decision sections: numbered rules, no counts.
10. One document, one source: the copies (file, artifact, Confluence) are generated from a single source, not maintained by hand. In machine tickets the source is the artifact; see `../SKILL.md`.
11. Write only what was asked. No "what this forces us to decide" box, no confidence table, no note at the end saying what the change cost. In terminal answers: confirm what was done and stop. Exception, always said and short: an unverified fact, a step that failed, an irreversible consequence.

## 3. Evidence

1. Nothing "assumed". Each claim is Measured or Stated (said by a source, quoted). Otherwise measure it or remove it.
2. An inference is never written as fact. Test: can I point to the output line that proves it? If not, rewrite it as a marked assumption.
3. Observed, assumed and undecided are kept explicitly apart.
4. Every absence is qualified: "I did not see X with method Y", never "there is no X". Say what was seen, with which method, and what was not reached. What cannot be determined is said, or written as a labelled hypothesis, with what would be needed to confirm it.
5. Present, running and used are three things. "In use" or "not used" carry date, command and measured window; without that, "use not determined". The window is part of the measurement: "zero installations in the history" is only valid with "in the retained period". Age is not use: the last write date is a supporting metric, the criterion is use measured on the consumer's side.
6. Every number has the date of measurement. Totals from several sources carry the date of each.
7. Raw command output goes to `evidence/<date>-<command>.txt`; documents cite numbers, the proof stays retrievable.
8. Do not attribute to a document what it does not say: go back to it and confirm before writing "document X says Y".
9. An address or DB in code is "according to the code"; assert it only with an open connection or a log. The name of a script, account or folder says only what the name says.
10. Before announcing a fix, check units (GB and GiB) and confirm the edit was applied. After renumbering, confirm the cross-references one by one.
11. Every command written runs as it is and is read-only, or is marked if it writes.
12. No secret value anywhere, `evidence/` and `scripts/` included. Write the account name and where it lives (`[removed — see secrets manager]`). Collect by allow list (only names of servers, databases, tables, accounts), never print a whole configuration file; if credentials show up in clear text, record that they exist, where and of what type, without extracting them.
13. An inference looks measured in these cases, and is not written as fact: SFTP logins ("logged in N times", not "sends"); `whois` (gives the network, not who uses it); two things on the same date (both dates, the cause only with proof); a symptom and a strange process (one does not explain the other without the service log); "parsing" or "processing" in a log (not a save without the write line or a `SELECT`); a log rewritten on each run (only says the last run); a product name (says only what the name says); no program seems to use a resource ("no impact" only with the dependency table filled in); a total from several sources (the date of each).

## 4. Titles and structure

1. A finding's title starts with the concrete noun (first 3 to 5 words) and carries the measured fact with number and date. No consequences, verdicts or recommendations. Full sentence, no dangling possessives. The consequence goes in the body, written as fact.
2. Each file answers one question and has fewer than about 200 lines. More than that: it answers two questions (split) or carries history (delete).
3. Tables for what can be enumerated (hosts, columns, gates). ASCII diagrams for paths and decision trees.
4. Skills and guides contain only rules and steps, no stories, no PRs, clients, file:function or measured numbers.

## 5. Before calling it done

1. Each file answers one question, named in the `README.md` table.
2. "In three lines" is true on its own.
3. No sentence depends on chronology.
4. Each number has a date, each absence has a method, each assumption is marked.
5. No secrets. Gaps and blockers named.
6. Reread sentence by sentence: for each claim, the line of `evidence/` that proves it.
7. Reader test for everything the PM or another engineer will read: 5 to 8 questions answered only from the text by a reader without context. A wrong answer or "it is not in the document" is a gap in the document, never in the question. Each term flagged as unknown is explained or removed.
