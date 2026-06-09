# AGENTS.md

This repository is a workshop challenge. Treat the learner as the product
owner and yourself as an assistant producing reviewable documentation.

## Rules

- Do not invent database behavior that is not supported by `schema/legacy_crm.sql`.
- Mark uncertain conclusions as assumptions or open questions.
- Prefer plain-English documentation over clever diagrams.
- Keep changes scoped to `docs/data-dictionary.md` and `docs/audit-notes.md`
  unless the learner explicitly asks for supporting notes.
- Before finishing, compare every claimed relationship against the SQL.

## Definition of Done

- `docs/data-dictionary.md` explains every table.
- `docs/audit-notes.md` identifies risks and verification steps.
- `npm test` passes.
