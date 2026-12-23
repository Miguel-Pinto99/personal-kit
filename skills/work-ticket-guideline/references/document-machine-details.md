# Step detail — documenting a machine

The steps and their order are in `../types/document-machine.md`. Here is only the detail that helps carry out each step, with the same numbering. Commands: `inventory-commands.md`. Writing rules: `writing-rules.md`. Security rules: `../SKILL.md`, section 8, and the domain's file in `domains/`.

Base rule: on machines you only read. Deleting, moving, stopping, restarting or changing configuration needs an explicit order for that action, on that machine. When in doubt whether a command writes, hand the command to the user.

## 1.1 Read Jira

Read the description, all comments and the linked tickets. The output of this step is not a summary: it is the list of scope ambiguities, that is, what the request does not decide and that changes the work depending on the answer. Write it before touching any machine, in `01-request.md`.

## 1.3 Ticket folder

Type A of `../ticket-folder/skeletons.md`. Create the files with just the title and fill them in as each step ends, not at the end, from memory.

## 1.4 Confluence and SharePoint

Everything you read is a hypothesis. A planning document describes what someone believed on one day; the machine describes what is. When they differ, the machine wins.

- Keep the ID of each page read.
- Read the sources in parallel, one reader agent per source (Confluence and Jira; SharePoint; other tickets' folders). Each writes `evidence/YYYY-MM-DD-<source>-about-N.md` with literal quotes and the origin of each.
- Confluence search (CQL) is incomplete: it does not prove absence.
- On SharePoint: the machine's inventory sheets and folders, if they exist. They are old inventories.
- Output: the list of claims to verify, one by one, each with its origin. Write it in `02-known-facts.md`.

## 1.5 GitHub

Search for the IP, then the machine name and the names of images, containers and folders as they show up. Read the README of the repositories found: a hand-made installation is only written there.

## 1.6 Access

Before the first `ssh`, confirm the network (commands in `inventory-commands.md`, access section). Some networks are only reachable with the VPN on. If port 22 of several machines on the same network does not answer and that of a machine on another network does, the VPN is off: ask the user to turn it on. An open port does not prove the machine exists. The SSH host key can be the same on several cloned machines: print the `hostname` in each collection.

Answer in writing, before logging in:

| Question | What to record |
|---|---|
| Which account | And whether it has sudo, read in the main `/etc/sudoers`, not only in `groups` and `sudoers.d/` |
| Which key | And how it got there |
| Which network | VPN, bastion or direct route |
| What it implies | If the key stayed on the host, that is a change to the host: record it |

The temporary access password lives in the secrets manager and is never written. If automatic mode blocks a read over SSH, do not work around it: hand the command to the user, who pastes the output. Output: `03-access.md`.

## 1.7 Inventory

Passes 1 to 7 are listed in `../types/document-machine.md`.

- Each pass produces a dated file in `evidence/` with the raw output. The summary comes after; the raw output is there to correct it.
- First read the history the machine already keeps (service records, each program's logs, `auditd`) and note the window each record covers. Connection sampling only covers what no record keeps; if it is needed, start it at the beginning of pass 2.
- Check the size of a log before reading it. A log without rotation is a finding: size and date of the first line.
- A file's name may not be its identity: some systems store by hash and keep the names elsewhere. Confirm how the system names what it stores before concluding something does not exist.
- Note what was not measured and why. That list is work left to do: everything that can be measured with the access you have is measured now. Only what needs something missing stays (credential, authorisation, window), with that reason next to it. "I did not measure because I did not run it" is not a reason.
- Credentials: if they show up in clear text, record that they exist, where and of what type. Do not extract values or make a survey of them. Extract by allow list (only names of servers, databases, tables, accounts), never print a whole configuration file, and after each collection search for `pass|secret|token|key|login` and replace what shows up with `<redacted>`. The `sudo` password goes in a scratchpad file, never in arguments.
- Small commands, one at a time, readable. Large blocks and loops over several machines are blocked.

Output: `04-inventory.md`.

## 1.8 See what is alive

Present, running and used are three things. Each inventoried artefact (package, container, image, port, rule, cron, unit, key, account, mount, data file) carries its last measured use and the command that measured it. Only three states:

| State | When it is written |
|---|---|
| Used, last use on `<date>` by `<command>` | There is a measurement that proves it |
| Present and unused since `<date>` | There is a measurement showing the absence, with the window it covers |
| Use not determined | No measurement; say what would be needed |

Measurement rules:

- Tell failure from waiting: an importer that looks for the day's file before the supplier publishes it logs "not found" and then succeeds. Only what has no success at all in the period counts as failure, and state the period.
- When the log does not show the write, confirm in the DB with `SELECT`: the most recent date and the rows per run. It is also the way to know since when an importer has been failing. Write the script (only `SELECT` and `SHOW`, time limit per query, credential read on the machine and never printed) and hand the command to the user if automatic mode blocks it.
- Cron error mail proves nothing. Errors are read in each program's logs.
- Age is not use. On shares mounted with `noatime`, reads are not recorded: an image written years ago and read every day still looks "old". Age is a supporting metric; the criterion is use, measured on the consumer's side.
- A log rewritten on each run only says the last run failed, not since when.

## 1.9 Dependencies

Who depends on the machine and what it depends on. This has always been the part most often done badly. Passes 9 to 11 in `../types/document-machine.md`.

- Ask the protocol, not the documents: a service that talks to the machine identifies itself when doing so.
- Methods that give false negatives: looking for mounts in `/etc/fstab` (Docker mounts outside it), old listing tools of the protocol, state tables only written by a mount path no longer used. A listening port is a property of the server: a client listens on nothing.
- After you have the list, go to the clients: what runs there, with which volumes, and what is stopped and why. A stopped service with the recorded error message is proof no document gives.
- The opposite direction: shared folders from other machines, databases, configuration read from outside. A `hard` mount of a machine that stops leaves programs waiting, with no error or alarm.
- On a machine with containers, `ss` on the host does not see the containers' connections (look from inside the container's network). A VPN or a proxy can do NAT: a connection that seems to come from the machine may be a person coming in through the VPN.
- Who writes to a DB may be on another machine, under another account and another mechanism (the `root` crontab of another host). Only sampling the sessions on the DB, at the time the jobs run, shows it. Who reads is seen from the accounts: which objects are granted to it and which container or cron uses the account. An account with access that no program uses is written "has access; no program found using it".
- What each program launches on behalf of another (scheduler, Nomad, Prefect) does not appear in the crontab or in `docker ps`: read the agent's log, count requests per month and image, cross-check with the local images.
- External sources: who owns each outside address that appears in the records (`whois`). The registry gives the network, not who uses it.

**Data map.** One line per program (cron, incron, timer, service, container, flow launched by an agent): which machine, database and tables it reads from; which machine, database and tables it writes to; where else it sends. List from all sources, because each proves one thing:

| Source | Proves | Does not prove |
|---|---|---|
| The machine (crontab, configuration, records) | That it runs, with which parameters, the last run | That the connection works or that it saves |
| The containers (environment, image, command) | With which configuration they start | What they do afterwards |
| The DBs (`SELECT` only) | That the table received data, and when | Who wrote it |
| The code on GitHub | Where it points and which tables it uses | That it runs, or where |

Assert only with an observed connection or a record from the program. If the only source is the code or configuration, write "according to the code". If it was not measured, "not verified" and what is missing. The shape of the table is in `../ticket-folder/templates/05-dependencies.md`; the raw collection goes to `evidence/YYYY-MM-DD-source-destination.txt`. Source and destination of each program go into the "Reads from" and "Writes to" columns of the report.

**Already migrated?** Before writing a task as "to migrate", find out whether it already runs elsewhere or was replaced. A task stopped on the old machine may be stopped because it already runs on the destination.

| Source | Proves | Does not prove |
|---|---|---|
| Confluence (destination pages, plan, runbook, cutover records) | What was planned or recorded | That it runs |
| Jira (migration tickets, with comments) | The decision and the date | That it runs |
| GitHub (Nomad jobs, stacks, workflows pointing to the destination) | Where it is configured to run | That it runs |
| Destination machines, read-only | That it is installed or running | That it produces data |
| Destination DB (writes after the old task stopped; who is connected) | That someone keeps writing | Who it is |
| Old scheduler | When it stopped | Why it stopped |

Cross-check at least two sources. If the task stopped on the old machine and the destination still receives data, there is another writer: find it before concluding. If nothing is found, write the method: "not found in Confluence, Jira, GitHub or in <destination machines read>". Proof: `evidence/YYYY-MM-DD-already-migrated-<source>.md`. The result goes into the Status of each task and into the "Already on destination" column. Output: `05-dependencies.md`.

## 1.10 Databases

Credentials through the secrets manager (map in `credentials.md`). Only `SELECT` and `SHOW`. Password via stdin, never as an argument. Application accounts are usually restricted to the host where the application runs: read from there.

## 1.11 Save what was measured

Ticket folder updated: `evidence/` with the raw output, and `README.md` with the Status. Go through the "left to measure" list (1.7) before saying it is done.

## 2.1 and 2.2 Report structure

Documenting is not reporting: the report is another artefact, for the PM and for whoever decides the migration. It is built with the user, finding by finding (see 3.1). The template is `../ticket-folder/templates/REPORT-machine.md`.

| Part | Rule |
|---|---|
| Title | `# Machine .N` |
| Ticket line | `ABC-<n> · <project or migration>`. No IP or context block |
| Index | Two-column table; sections in bold; titles of 2 to 5 words |
| CRITICAL | In this order: Tasks per client; The machine (what the tasks share); Open points |
| SECONDARY | `## <N> findings that do not change the plan`, numbered next. The machine's figures (system, CPUs, memory, disk, uptime) go in one finding |
| Numbering | Groups `1a`, `1b`…; the next group `2a`; no gaps |
| Separators | `---` before each section |

**Tasks per client.** Opening paragraph, summary table (`Section | Tasks | Failing or stopped | Already on destination | Undecided`), legend of the diagrams, and one section `### 1a. <Client or group> — <measured fact>` per client or internal group. Each section has two or three sentences, the table `# | Task | What it is | When | Reads from | Writes to | Status | Decision` and a diagram.

- Tasks are numbered 1 to N across the whole report, one line per task. Continuous services get `—` in `#`.
- "Reads from" and "Writes to" name exactly machine · database · tables or views, and the account used; mail: server, sender, recipient and whether it is enabled in the code; Teams: the webhook's domain (the path is secret). "Forecasts and support tables" is not enough: the table name. These cells are content, not evidence.
- When "Already migrated?" gave proof, the Status starts with **Already runs on the destination** or **Replaced by <X>**, with where and whether it is plan, configuration or measured fact. What was not determined goes to the open points.
- Long details go in a bold **Note:** in the Status cell.

**The machine.** One subsection (`2a`, `2b`…) for each of these that has facts: machines that use it; configurations on other machines that name it; code on GitHub that names it; what it depends on (inside and outside the organisation); and whatever the machine calls for. What concerns a single task stays on its line.

**Open points.** `### <n>a. Everything that is open — N points`, table `# | What is open | See`. Gather here the "not verified" and the "Already migrated?" still to determine; the first line is the missing decision. With none, the section is deleted.

**Diagrams.** One per client section, `flowchart LR` with the seven `classDef` lines of the template. One subgraph with the machine's tasks; sources on the left, destinations on the right. Dashed grey: turned off, stopped or deleted. Dashed arrow: connection that fails or brings nothing. Red: only tasks with a decision to turn off.

**The decision.** The report does not decide. The "Decision" column of each task stays empty until the user decides; the agent never fills it in. Until then the task counts in "Undecided" and in the open points. The value has the same shape in every line. Do not change the finding's title or put a loose verdict in the text. When the user's decision is generic ("the others are intrinsic or deprecated"), the task-by-task distribution is the agent's job, shown to the user to correct.

**CHANGES** does not exist in the template: a later ticket that touches the machine adds a section to the report, with no dates in the title.

## 3.1 Plan

Present, in this order: the structure of the document; the findings, one by one, for the user to decide what goes in; and the execution steps, each marked simple or attention, how it is verified and how it is undone. What does not survive this conversation should not be in the report.

## 5.1 Write the document

- The artifact is the source. Confluence and `REPORT.md` are copied from it by script; any change goes through the artifact and the rest is regenerated.
- Finding titles: concrete noun first, measured fact next, no consequences (see writing rules, section 4).
- Every edit by script counts what it applied and prints what it did not find: a replacement on an anchor that has already changed gives no error, it does nothing.
- After renumbering, confirm the cross-references one by one ("see 4b").
- Side analysis (criticising the plan, comparing with an earlier survey) is not a finding about the machine: its own topic file, outside the report.

## 6.2 Measure again

The agents choose a sample of the report's facts and measure them again on the machine with the commands in `inventory-commands.md`. Each `Already runs on the destination` and each "not found elsewhere" must have a source and say whether it is plan, configuration or measured fact.

## 7.1 Publish

The domain's space and parent page (in its file, in `domains/`), title `.N — <name in 1 to 3 words>`. Content equal to the artifact. If the machine already has a page written by someone else, do not create another or change what is there: the report is added at the end, in the page's language. After publishing, reread the page and compare it with the artifact by script, word by word.
