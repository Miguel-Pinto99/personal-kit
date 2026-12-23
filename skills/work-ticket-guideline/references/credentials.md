# Credentials map

Says **where** each credential lives (password manager or secrets manager), never the value. The example row is fictitious.

| Domain | What for | Read login | Write login | Where the value is | Only from |
|---|---|---|---|---|---|
| Example Store (fictitious) | DB `example_store` | `store_ro` | `store_rw` | <secrets manager: project / environment / path> | <machine or network, if restricted> |

Rules: try the next login in the same row if one fails; SELECT only; the write login only with an explicit order from the user.
