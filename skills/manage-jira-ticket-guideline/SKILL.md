---
name: manage-jira-ticket-guideline
description: Create, search and manage Jira issues in the Atlassian instance set in this skill, via the claude.ai Atlassian MCP. Use for "criar ticket", "cria uma task", "jira", "issue", "task no board", or searching the board. Does NOT cover working a ticket (investigating, documenting, coding, closing it) — that is the skill `work-ticket-guideline`. Comments and transitions need a draft and an explicit ok.
---

# Jira

Create, search and manage Jira issues in your Atlassian instance through the **claude.ai Atlassian MCP**.

Working a ticket (reading it, documenting, changing machines, code, backfill, closing) is the skill `work-ticket-guideline`, not this one.

## Instance constants

Fill in once per job. If a value is empty, ask the user or read it through the MCP (`getAccessibleAtlassianResources` for the cloud id; `discover` for projects and issue types), then write it here.

| Constant | Value |
|---|---|
| Cloud ID | |
| Site | |
| Default project (name, key, id) | |
| Project type | |
| Issue type: Task (default for "task") — name and id | |
| Issue type: Epic — name and id | |
| Issue type: Subtask — name and id | |
| Issue type: Spike (research/exploration) — name and id | |
| Issue type: Tech Debt — name and id | |

## Hard rules

1. **NEVER create, edit, transition, comment, or delete anything without explicit user authorization.** Draft first, show the user, wait for an explicit "yes / cria / go".
2. **ALWAYS confirm the target project** before creating — the default is the one in the table, but ask "É mesmo no <nome> (<KEY>)?" every time.
3. **NEVER create a Jira project.** If it ever seems required, stop and ask the user first.
4. If the MCP is not authenticated, tell the user to run `/mcp` → select "claude.ai Atlassian MCP" → complete browser auth.
5. **Comments and transitions:** draft first, show it, wait for an explicit ok. Ask whether to edit an existing comment or add a new one. Never move a ticket past In Acceptance.

## Standard workflow for creating a ticket

1. **Confirm project** (default from the table; ask if it's really that one).
2. **Gain context**: search the board for similar existing tickets before drafting. Use `searchJiraIssuesUsingJql`, e.g.
   ```
   project = <KEY> AND text ~ "<keywords>" ORDER BY created DESC
   ```
   Report any near-duplicates to the user.
3. **Draft** a clear `summary` (title) and `description`. Show them to the user. Do NOT create yet.
4. **On explicit approval**, create via `createJiraIssue`.

## MCP tools

All take `cloudId` = the value in the table above.

- Direct: `getJiraIssue`, `searchJiraIssuesUsingJql`, `createJiraIssue`, `editJiraIssue`, `addOrEditJiraIssueComment`, `listJiraIssueComments`, `transitionJiraIssue`, `atlassianUserInfo`.
- Anything else (project list, issue-type field metadata, available transitions, account lookup): `discover` with the goal, then `executeRead` with the returned operation name. Never guess an operation name.

## Operator rules (acceptance and comments)

- Acceptance only once the acceptor can use the result in production.
- Comments at most 4 lines.
