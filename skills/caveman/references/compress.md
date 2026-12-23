# Compress a memory file

Claude applies these rules directly to the file (no scripts). Goal: fewer input tokens, same information.

## Which files
- Only natural language: `.md`, `.txt`, `.rst`, `.typ`, `.typst`, `.tex`, extensionless.
- Never touch code or config files: `.py`, `.js`, `.ts`, `.json`, `.yaml`, `.yml`, `.toml`, `.env`, `.lock`, `.css`, `.html`, `.xml`, `.sql`, `.sh`.
- Never compress a `*.original.md` file.
- Unsure whether something is code or prose: leave it unchanged.

## Steps
1. Save the backup as `FILE.original.md` before overwriting. If that backup already exists, stop and ask.
2. Compress the prose and overwrite the file.
3. Compare with the backup: headings, code blocks, inline code, URLs, paths and bullets all there. Fix only what is broken.

## Preserve exactly
- Code blocks (fenced or indented), with their comments, spacing and line order
- Inline code, commands, environment variables
- URLs, links, file paths
- Technical terms, proper nouns, dates, version numbers, numeric values

## Preserve structure
Headings (exact text), bullet nesting, numbered lists, tables (compress cell text only), frontmatter.

## Compress
- Drop articles, filler, pleasantries, hedging, connectives ("however", "furthermore")
- "in order to" → "to", "make sure to" → "ensure", "the reason is because" → "because"
- Drop "you should", "remember to": state the action
- Short words ("use" not "utilize"). Fragments OK
- Merge redundant bullets; keep one example per pattern

> You should always make sure to run the test suite before pushing any changes to the main branch.

becomes

> Run tests before push to main.
