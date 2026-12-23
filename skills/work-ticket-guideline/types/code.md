# Code

Common steps (Jira, folder, DBs, report, closing, review by agents): `../SKILL.md`.

## 1. Context (alone)

1.1 Read Jira.
1.2 Look at the project folder and memory.
1.3 Create the ticket folder (`../ticket-folder/how-to-organise.md`).
1.4 Read the `docs/` of the repos involved.
1.5 Look on GitHub at the code, open PRs and recent commits.
1.6 See where it runs today: repo, job, machine, schedule. In a data flow ticket (new importer or exporter), also map where the data comes from and where it goes.
1.7 Log in to the machine and check it is healthy: latest runs and logs.
1.8 Look in the DBs at the tables the change touches and who reads and writes them (secrets manager; `../references/credentials.md`).
1.9 Run the tests that already exist, before changing anything.
1.10 See how similar cases are done in shared code and in other similar projects.
1.11 Save what was found in the ticket folder.

## 2. Report

2.1 Terminal, starting with the introduction (`../SKILL.md`, Terminal report and artifact). No artifact, unless the user asks. The source is the ticket folder.

## 3. Plan

3.1 Execution steps, each marked simple or attention, with verification and way to undo.
3.2 Wait for validation.

## 4. Mode

4.1 Ask: automatic or step by step.

## 5. Execution

5.1 Create a worktree from `origin/main`: `git fetch origin` and `git worktree add --no-track -b <branch> ../<repo>.worktrees/<branch> origin/main`.
5.2 Write the code (skills `write-code-guideline`; `create-migration-guideline` when there are migrations).
5.3 Update the repo's `docs/` and the ticket folder.

## 6. Testing

6.1 The repo's tests and lint.
6.2 Local end-to-end test, with local Docker and data if needed. Creating a throwaway local Docker container and writing to its DB is done without asking; say so. Any other DB write needs explicit ok.
6.3 Opus agents review the diff.
6.4 Opus agents review words and structure, in the folder's `.md` files, in the repo docs and in the artifact if it exists.
6.5 The agents point out discrepancies between the code and the docs, including old docs the change touches.
6.6 The agents talk to each other until consensus.
6.7 Propose a conclusion for each discrepancy (fix the code or the doc); the user validates.
6.8 Show the final diff.

## 7. Closing (with ok)

7.1 Commit, push and PR. The job's PR only after the code PR is merged.
7.2 After the deploy (through the project's process): confirm the job ran and wrote what was expected.
7.3 Jira comment with this model (rule in `../SKILL.md`, Closing):

```
The <plain name> <importer/exporter> has been in production since <date>: it brings <data> from <source> to <destination>, every <frequency>.
<Validation: the data matches the source / was compared with the legacy one.>
The <old one> has been turned off since <date>.
```

7.4 Hours.
7.5 Move the ticket.
