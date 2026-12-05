---
name: gcp-migration-tool-diagnosis
description: Scorecard diagnosis of a cloud-to-GCP data or pipeline migration tool (for example Snowflake to BigQuery). Reads it as six roles (software, tool, data, migration, platform, infrastructure). Use when asked to diagnose, audit or assess the whole tool or one accelerator and rank its gaps; for a single failing run use diagnosing-bugs.
---

# Diagnose a cloud-to-GCP migration tool

Output: six role passes, a 12-area scorecard with `file:line` evidence, the top 10 gaps ranked by risk, and
a phased backlog.

## Workspace rules (these override anything below)

- Work inside one activated target (see `$workspace-coach`). Source code is read-only for the whole diagnosis.
- Write only to the target's notes home: its `docs/diagnosis.md`, `docs/architecture.md` and `.ai/`, or the
  separate notes project when the target keeps its notes outside the repository.
- No commit, push, branch, worktree or PR change without the owner's explicit go-ahead.
- No live call to Snowflake, Google Cloud, a paid API or a model without the owner's go-ahead and budget.
  Source access is tier 0 (read) of `workspace-coach/references/source-change-policy.md`.
- A check counts only if it ran: record the exact command and result, and write "not run" for the rest.
- Every score names its **mode**: `offline` (tests, fixtures, code read) or `hosted` (a real run on the
  deployed system). Offline evidence caps a score at 2.
- Keep secrets, data values, query text and real account names out of every file.

## Context to load

- The target's own state and index files, then its latest session note for defects already known. Cite
  known defects by their existing ids; score from them and add only what is new.
- Domain research, when the workspace has the topic: `research/topics/gcp-migration-tooling/CONTEXT.md`
  (open `REPORT.md` sections only for the area being scored).
- Live checks, with the owner's go: `bqms` MCP for a translation, `bigquery` MCP for dry-runs and schemas,
  skill `bigquery-migration-validator` for validation evidence.
- GCP and Snowflake limits come from current docs, cited by URL, never from memory.

## Step 1: Map

Write `architecture.md`: entry points and config; where source-specific logic lives; where run, table and
chunk state is stored; where types are converted; how SQL and pipelines are translated; validation code;
tests, CI, IaC, secrets handling; and **every place the code names a cloud object, permission, limit or
image**, each paired with the Terraform or config line that provides it.
Done when every top-level package appears in the map and every named cloud dependency has a provider line
or is marked "no provider found".

## Step 2: Role passes

Read the tool as six reviewers: software engineer, tool developer, data engineer, migration engineer,
platform engineer, infrastructure engineer. Questions, owned areas and the skill or agent for each:
`references/role-passes.md`. Standard is one session doing all six; the parallel variant (one subagent per
role) runs when the owner asks for it.
Done when every role has at least one finding or an explicit "nothing found, looked at: …" line.

## Step 3: Score 12 areas

0 absent, 1 ad hoc, 2 works with gaps, 3 production-ready. No evidence means 0 or 1, with what is missing.

1. Scope and inventory: tables, views, UDFs, procedures, tasks, streams, pipes, stages, grants, policies
   stored as data with sizes and dependencies.
2. Connector design: one contract (discover, schema, extract, changes, validate); a new source touches no
   core code.
3. State and resume: durable run/table/chunk state; resumes after a crash.
4. Idempotency: staging, validate, atomic swap or MERGE; deterministic chunk ids.
5. Type mapping: one versioned table with edge-value tests (precision, time zones, semi-structured, NULL
   vs empty string, identifier case).
6. Incremental and CDC: watermark or change tracking, deletes, schema-drift policy.
7. SQL and pipeline translation: BQMS (with metadata zip) or SQLGlot; dry-run gate; tasks, streams, dbt,
   Airflow covered.
8. Validation evidence: schema, aggregate and row-level checks stored in BigQuery; sign-off report per
   table; cutover gated on green.
9. Security: key-pair auth, Secret Manager, no service-account key files, least privilege, private
   connectivity, masking mapped to policy tags.
10. Observability and cost: logs and traces by run id; OpenLineage events; cost estimate before and
    actuals after.
11. Operations and cutover: plan then apply, parallel-run reconciliation, cutover and rollback runbooks,
    and a release path that deploys every component together.
12. Engineering hygiene: unit, contract and integration tests on golden data; CI gates; Terraform; a test
    that exercises real IAM conditions and service limits, not only fakes.

Done when all 12 rows carry a score, a mode and at least one `file:line` or run record.

## Step 4: Run checks

The repo's own tests with coverage, linters, type checks, and a security scan (Semgrep, secret scan,
dependency CVEs) using tools already on the machine. Record command, result and duration.

## Step 5: Gotchas

Search the code for how each item in `references/snowflake-bigquery-gotchas.md` is handled; one line each: handled at
`file:line`, not handled, or not applicable (with the reason).

## Step 6: Golden-path run (owner's go + non-production only)

Three tables (one wide with awkward types, one large, one with updates and deletes): migrate, kill the run
once midway, re-run, validate. Log every stop with evidence. Without the go, write "not run".

## Step 7: Report and hand off

Write `diagnosis.md` (append a dated section if it exists): scorecard; findings per role; top 10 gaps ranked data
correctness, then security, then operability; backlog in phase order with gates (1 Harden: 3 golden tables
survive a kill and re-run; 2 Validate: report per table; 3 Pipelines: 2-week parallel run reconciles;
4 Scale out: new source, no core change); checks run and not run; open questions for the owner.
Update the notes home's `.ai/STATE.md` (exact next action) and `.ai/TASKS.md`, and write a dated
`.ai/sessions/` note. Close with the single highest-risk gap and the first Phase 1 task.
