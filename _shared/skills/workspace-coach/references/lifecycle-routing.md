# Lifecycle routing: which skill for which step

Skills rarely load on their own when a request is worded differently from
their description, so pick the skill here and invoke it with the Skill tool.
Use the first row that matches. For a typo or a one-line fix, use no skill.
Whole chains by request are in `$workspace-coach` Step 2 (`/dev <request>` is
its short form); this table is the per-step lookup behind them.

| Step | Request sounds like | Skill |
|---|---|---|
| Think | stress-test my idea / plan / design | `grilling` |
| Think | a decision only someone else can answer (owner, client, reviewer) | `to-questionnaire` |
| Think | about to make an irreversible or boundary-crossing decision (cutover, contract, apply, data migration) | `doubt-driven-development` |
| Plan | plan / implement / review a slice in a repository that ships its own engineering skill | that repository's skill first (named in its `AGENTS.md`) |
| Plan | break this plan or spec into tasks, slices, tickets | `to-tickets` |
| Plan | map source schemas to target schemas before pipeline code | `schema-mapping` |
| Build | any code change | `karpathy-guidelines` |
| Build | Terraform tests, style, module refactor | `terraform-test`, `terraform-style-guide`, `refactor-module` |
| Build | move a dbt project to another warehouse | `migrating-dbt-project-across-platforms` |
| Build | BigQuery cost, partitioning, query performance | `bigquery-optimization` |
| Build | translate Snowflake / Teradata / Oracle SQL, DDL or procedures to BigQuery | `bigquery-migration-sql-translator` (MCP server `bqms`) |
| Build | extract source metadata or query logs for assessment and translation | `bigquery-migration-metadata-extractor` |
| Build | generate source export SQL (Parquet unload) or load staged files into BigQuery | `bigquery-migration-data-exporter`, `bigquery-migration-data-loader` |
| Build | anything that would change a migration's source system | `workspace-coach/references/source-change-policy.md` |
| Build | find datasets / tables / assets in a Google Cloud project | `discover-assets` |
| Validate | about to say done, fixed, passing | the gate in `karpathy-guidelines` section 4 |
| Validate | does the code do what the spec / plan / scope doc says | `spec-to-code-compliance` |
| Validate | prove migrated tables match the source (schema, aggregates, rows) | `bigquery-migration-validator` |
| Validate | review the diff | built-in `/code-review` |
| Validate | review feedback arrived (PR comments, review doc, client review) | `receiving-code-review` |
| Validate | audit dependencies before a release | `supply-chain-risk-auditor` |
| Diagnose | diagnose / audit / assess the whole migration tool or an accelerator; "why does the system keep breaking" | `gcp-migration-tool-diagnosis` |
| Diagnose | broken, failing, flaky, slow, wrong output | `diagnosing-bugs` |
| Diagnose | a BigQuery job or query failed or got slow / expensive | `bigquery-troubleshooting` (with `diagnosing-bugs`) |
| Diagnose | a pipeline run failed (Glue, SAP, Airflow) | agent `agents/pipeline-triage`, then `diagnosing-bugs` |
| Guard | any DROP, TRUNCATE, delete, destroy, `rm` on real data or infra | `accidental-data-loss-prevention` |
| Learn | the problem is solved; keep it from recurring | `compound-learning` |
| Learn | what in the setup cost this session effort | `retro` |
| Learn | writing a skill, AGENTS.md, START prompt or orch `--task` | `writing-for-agents` |
| Validate | review error handling, test coverage or type design in depth | `pr-review-toolkit` agents |
| Research | a question that needs current external facts | `local-web-research` in a research topic |
| Start | continue where the last session stopped | `resume-work` |
| Close | end, save context, fresh session | `handoff` |
| Close | end of day | `daily-summary` |

Migration work (a cloud-to-GCP data or pipeline migration tool): what is installed and how to ask for each
part is in `docs/MIGRATION-DEV-ENVIRONMENT.md`; MCP servers `bqms`, `bigquery`, `google-docs` are set up in
`tools/gcp-mcp/README.md`.

Every vendored skill carries a "Workspace rules" block that overrides its
upstream text, a `SOURCE.md` with the pinned commit and licence, and a
`LICENSE`. The list and the update procedure are in
`_shared/skills/VENDORED.md`.
