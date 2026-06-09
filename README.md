# ACDC BYOA 101-1-3: Messy Legacy Database Audit

Welcome to the Day 1 boss challenge for ACDC 101.

You are acting as the AI Product Manager for a legacy database audit. Your job
is not to hand-write every note. Your job is to direct an agent, verify its
work, and commit a clear data dictionary that a human reviewer can trust.

## Scenario

The workshop team inherited a small slice of a legacy CRM database. It grew by
copy-paste over several years, so table names, stored procedures, and data
flows are inconsistent. Leadership needs a plain-English map before anyone
touches production code.

The database is represented in `schema/legacy_crm.sql`.

## Your Mission

Use your own agent tool, such as Claude Code, Cursor, Codex, or another
repository-aware assistant, to inspect the schema and produce reviewable
documentation.

Commit your final work in a pull request or forked repository.

## Deliverables

Create or update these files:

- `docs/data-dictionary.md`
- `docs/audit-notes.md`

Your data dictionary must include:

- A table-by-table summary in plain English.
- Important columns, primary keys, and foreign-key relationships.
- Inferred business workflows.
- Ambiguities or assumptions that require human confirmation.

Your audit notes must include:

- Dead or suspicious logic.
- Data quality risks.
- Performance or maintainability concerns.
- The agent workflow you used and how you verified the result.

## Suggested Agent Workflow

1. Ask your agent to inspect `schema/legacy_crm.sql` without modifying files.
2. Ask it to identify entities, relationships, stored procedures, and naming
   inconsistencies.
3. Ask it to draft the two documentation files.
4. Review the draft against the SQL yourself.
5. Correct hallucinations, add assumptions, and run the local validation script.

## Local Validation

This is a lightweight check. Passing it does not mean the work is correct; it
means your submission has the expected reviewable structure.

```bash
npm test
```

## Submission

Submit a GitHub repository or pull request URL back in the ACDC Portal boss
arena for `101-1-3`.
