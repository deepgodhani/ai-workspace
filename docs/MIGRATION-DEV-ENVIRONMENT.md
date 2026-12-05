# Migration development and QA environment

What this workspace gives a session that builds or tests a cloud-to-GCP data migration tool (first source:
Snowflake, target: BigQuery), and how to ask for each part. Set up 2026-12-05.

## What is installed

| Layer | What | Where |
|---|---|---|
| Routing | A table printed at session start that maps a request to a skill | `_shared/skills/workspace-coach/references/lifecycle-routing.md` |
| Diagnose | `gcp-migration-tool-diagnosis`: six role passes (software, tool, data, migration, platform, infrastructure), a 12-area scorecard with `file:line` evidence and a ranked backlog | `_shared/skills/` |
| Translate | `bigquery-migration-sql-translator` + MCP server `bqms` | skill + `.mcp.json` |
| Assess | `bigquery-migration-metadata-extractor` (Google's dumper: metadata and query logs) | skill |
| Move | `bigquery-migration-data-exporter` (unload SQL), `bigquery-migration-data-loader` (`bq load`, views) | skills |
| Validate | `bigquery-migration-validator` (schema, aggregates, rows) | skill |
| Check SQL offline | `sqlcheck.py` on SQLGlot | `tools/migration-qa/` |
| Query the target | MCP server `bigquery` (dry-runs, schemas; `execute_sql` always asks) | `.mcp.json` |
| Current Google docs | MCP server `google-docs` | `.mcp.json` |
| Review | `pr-review-toolkit` subagents (silent failures, test gaps, type design) and built-in `/code-review` | plugin, project scope |
| Guard rails | `source-change-policy.md` (what may touch a source), `accidental-data-loss-prevention` | `_shared/skills/` |

The Google skills are copies pinned to a commit, each with a "Workspace rules" header; the reasons and the
list are in `_shared/skills/VENDORED.md`. MCP setup and its rules: `tools/gcp-mcp/README.md`.

## How to use it

Start Claude Code at the workspace root. One entry covers everything: start the message with
`$workspace-coach` (Claude Code: `/workspace-coach`, or the short form `/dev`) followed by the request. It
picks the target, says the chain of skills in one line, then loads each skill at its step. The chain tables
are in `_shared/skills/workspace-coach/SKILL.md` Step 2. Useful openers:

| You want | Say |
|---|---|
| Diagnose the whole tool | `activate <target>; run the gcp-migration-tool-diagnosis skill, offline mode only` |
| The same, with one reviewer per role in parallel | `… run the gcp-migration-tool-diagnosis skill, parallel role passes, offline mode only` |
| Translate SQL | `translate sql/orders_view.sql from Snowflake to BigQuery with bqms, then dry-run it` |
| Check a folder of SQL without the cloud | `run sqlcheck on <folder> and list what fails` |
| Assess a source | `plan a metadata extraction for <source> with the metadata extractor skill; show me the commands first` |
| Prove a table matches | `use the validator skill: schema and aggregate checks for <tables>; show the config before running` |
| Decide on a source change | `does <change> fit the source-change policy? which tier, and what is the read-only alternative` |
| Review a branch | `/code-review`, or `review this PR with the pr-review-toolkit agents` |
| Look up a Google limit | `check in google-docs: <question>` |

## What a session will always ask first

- Any `gcloud`, `bq`, MCP or source-database call: it names the project, the dataset or bucket and the cost.
- Anything that overwrites or deletes (`--replace`, `CREATE OR REPLACE`, `rm`).
- Any commit, push or pull request.

## First run on a new machine

1. `_shared/skills/setup-skills.sh` (checks and links every skill into Claude Code, Codex and Kiro).
2. `tools/gcp-mcp/README.md` steps 1 to 5.
3. `uv sync --project tools/migration-qa`.
4. `bin/workspace-doctor`.
