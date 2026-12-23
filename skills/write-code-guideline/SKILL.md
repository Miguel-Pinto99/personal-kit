---
name: write-code-guideline
description: >
  Naming and clean-code rules for Python and SQL in any repo: clear, direct names; no
  shadowed Python built-ins; no names that collide with what already exists in the repo or in the
  shared submodules and internal libraries; where and how to write comments;
  and the lint checks to run on the changed files before calling code done. Load before writing or editing Python or SQL in any
  repo. Triggers: naming, variable names, nomes de variáveis, nomes claros, clean code,
  code cleanliness, rename, new class, new function, new table, new column, comments,
  comentários, comentar código, ruff, sqlfluff, many arguments, params class, dataclass de parâmetros.
---

These rules apply to the code you write or change in the current task. Existing code stays as it
is: renaming it is a refactor that needs its own ticket and PR, never a side effect of other work.

When the repo's own style rules conflict with these, the repo's rules win.

## 1. Clear names

- The name says what the thing is or does, in the domain's words: `asset_id`,
  `fetch_meter_readings`; never `data`, `tmp`, `res`, `obj`, `item2`.
- No type in the name: `users`, not `lst_users`, `users_dict` or `str_name`.
- A function that changes something says so: `save_…`, `delete_…`, `get_or_create_…`. A function
  named `get_…` never writes.
- Booleans read as a yes/no question: `is_active`, `has_readings`.
- Short names only in tiny scopes (a three-line loop, a comprehension).
- Abbreviations only when the repo already uses them for the same thing.
- One concept, one word. Before using a word, check which one the repo already uses for that
  concept and use it. Never introduce a synonym.

## 2. No shadowed Python built-ins

Never name a variable or function argument after a Python built-in: `id`, `type`, `input`,
`filter`, `map`, `list`, `dict`, `set`, `object`, `vars`, `help`, `format`, `hash`, `min`, `max`,
`sum`, `len`, `open`, `range`, `next`, `iter`, `all`, `any`, `str`, `int`. Inside that scope the
built-in stops working, and the bug only shows up when someone later tries to call it. Use the
specific name instead: `asset_id`, `query_filter`, `input_rows`, `params`.

## 3. No collisions with existing names

Before creating a new class, function, module-level constant, table or column:

1. Search for the name in:
   - the current repo, excluding `.venv` and `venv`;
   - the shared submodules of the repo;
   - the installed internal libraries, `.venv/lib/python*/site-packages/<package>/`.

   ```bash
   grep -rnwE --include='*.py' "(class|def) <Name>" . --exclude-dir=.venv --exclude-dir=venv
   grep -rnwE --include='*.py' "(class|def) <Name>" .venv/lib/python*/site-packages/<package>/
   ```
2. The same concept already exists: import it and reuse it. Do not define it again.
3. The name exists with a different meaning: choose a name that tells them apart, with a prefix
   that names the domain (`<Domain>Asset`), never a second `Asset`.
4. Say in the final reply which collisions you found and what you chose.

## 4. Names fixed from outside

When a name must match something external (an API JSON field, a database column, an environment
variable, a file format), keep the external spelling where the code meets the outside. Map it to a
clean name inside only if the repo already has a pattern for that (for example a pydantic
`alias`). These names are not violations; say which ones they are.

## 5. SQL

- `snake_case` for tables and columns.
- The same concept has the same column name in every table and model, unless that name breaks the
  next rule. Check the existing dbt models and migrations before naming a new table or column;
  section 3 applies.
- A column name does not repeat a word that is already in its table name. The column that holds
  the table's single measured or predicted value is `value` (in a forecast data table too), never
  `forecast_value` or `<table word>_value`. Its bounds are `lower_bound` and `upper_bound`.
- A table that stores several measures names each column after its measure (`wind_speed`,
  `temperature`), not `value`.
- Existing columns that break these rules stay as they are; renaming one is its own ticket.
- When the repo has a `.sqlfluff` file, lint the changed `.sql` files with it before finishing.

## 6. Comments

Where:
- Before every safety net: a guard, a check that raises, a lock timeout, a refusal in a downgrade.
- Before code that looks wrong but is deliberate: a hardcoded id, an order that matters, a workaround.
- Before an outside constraint the code cannot show: an API limit, a format quirk.
- At the top of a file applied by hand: how to apply it and what must run before it.
- Nowhere else. Never restate the code, never history ("was X"), ticket numbers, authors,
  commented-out code or section banners.

How:
- One line, two at most. English, unless the file is in another language.
- Start with what happens, as a plain verb: "Stop if …", "Fail after …", "Skip …", "Keep …".
- Name the condition by the thing (table, id, unit), not the mechanism (`to_regclass`, `last_value`).
- Add the reason after "so" or "because" only when the condition does not explain itself.
- No "must", no passive voice, no two sentences joined by a colon.
- Comments of the same kind in one file use the same pattern.
- Reread each one as someone who does not know the task: it must be clear in one read.

Example:
- Bad:  `-- The tables this file fills must exist: the migration ran first.`
- Good: `-- Stop if migration <revision> has not run (no <table> table).`

## 7. Many arguments → one params class

When a function or method takes many arguments (6 or more, not counting `self`), pass one dataclass instead.

- Name it `<Thing>RequestParams` and keep it in the same module as the function that takes it.
- Plain `@dataclass`: typed fields, defaults last. No frozen, no type coercion.
- Rules that the arguments must meet together go in `__post_init__` and raise `ValueError`.
- If it becomes an HTTP request, a `to_query_params()` method builds the query.
- Up to 5 arguments: keep plain arguments, they read better.
- Changing a public signature is a breaking change: bump the major version and list the callers in the PR.

## 8. Before calling it done

Run on the Python files you created or changed, with the repo's own ruff (`.venv/bin/ruff`; if
missing, `uv run ruff`; if missing, `uvx ruff`):

```bash
ruff check <changed .py files>
ruff check --select A,N <changed .py files>
```

The first command applies the repo's own rules. The second adds built-in shadowing (`A`) and
naming conventions (`N`), which the repos' configuration does not select.

- Fix only the findings on lines you wrote. Findings that were already there stay; list them in
  one line in the reply.
- Never run `--fix` together with `--select A,N`. Renames are done by hand, updating every use.
- Findings caused by external names (section 4) are allowed; say which.
- SQL: `sqlfluff lint <changed .sql files>` when the repo has a `.sqlfluff` file.
