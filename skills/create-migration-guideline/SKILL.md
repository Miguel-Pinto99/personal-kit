---
name: create-migration-guideline
description: >
  Alembic migration rules. Migrations are APPEND-ONLY — never edit an already-applied migration or
  the SQL seed files it runs; always add a NEW migration on top of the chain. Writing migration
  files is autonomous; executing them (alembic upgrade/downgrade, op.execute against a live DB)
  needs approval. Triggers: alembic, migration, alembic upgrade, alembic revision, revision, seed SQL.
---

## Append-only — never change applied migrations

NEVER edit an already-applied migration, nor the SQL seed files it runs (e.g. `alembic/scripts/<folder>/*.sql` run by an applied migration). Editing = rewriting history already applied in prod. Migrations are APPEND-ONLY.

To fix data/schema already seeded: ALWAYS create a NEW migration on top of the chain (UPDATE the existing rows). It runs after the seed in the chain → fixes both prod and fresh installs, without touching the old. Doubt → ask or new migration.

**Why:** a migration already run in prod is immutable; changing the seed it executes changes what a from-scratch `alembic upgrade` produces and diverges from the prod state.

## Execution safety

- Alembic migration **written to file** → autonomous (not executed).
- Executing migrations (`alembic upgrade` / `downgrade`, `op.execute()` against a live DB) → ask first. Exception: a throwaway local Docker container created for testing.

This specializes the general DB write rule in the global `CLAUDE.md`.

If the project has its own make targets for migrations, use them. The ones that execute against a database follow the rule above.
