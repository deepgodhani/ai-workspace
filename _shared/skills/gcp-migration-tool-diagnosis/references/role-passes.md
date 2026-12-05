# Role passes

Six reviewers read the same tool. Each pass answers its questions with `file:line` or run-record evidence
and feeds the scorecard areas it owns. A finding names the role that found it.

| Role | Owns areas | Questions | Use |
|---|---|---|---|
| Software engineer | 2, 12 | Are module boundaries enforced or only documented? Where are errors swallowed or turned into defaults? Do tests exercise the real contract or a fake of it? Which types allow invalid states? | `pr-review-toolkit` agents `silent-failure-hunter`, `pr-test-analyzer`, `type-design-analyzer`; `spec-to-code-compliance` against the plan docs |
| Tool developer | 2, 3, 4 | Can every command run twice? What does the user see when a step stops: a reason and a next action, or a stack trace? Is there a plan mode before apply? Are config and limits read from settings or hard-coded? | walk each entry point; kill-and-rerun reasoning per step |
| Data engineer | 5, 6, 8 | Is every type conversion in one table with edge-value tests? How are deletes, late rows and schema drift handled? What evidence proves a table is correct, and is it stored? | `references/snowflake-bigquery-gotchas.md`; `tools/migration-qa/sqlcheck.py`; `bigquery-migration-validator` (config review offline, run only with the go) |
| Migration engineer | 1, 7, 11 | Which source object types are inventoried, translated, or silently skipped? Is translated SQL dry-run before it counts? Does anything touch the source above tier 0 without a generated script? Is there a cutover and rollback runbook? | `bigquery-migration-sql-translator`, `bigquery-migration-metadata-extractor`; `workspace-coach/references/source-change-policy.md` |
| Platform engineer | 10, 11 | Can one run be followed end to end by its id across services? Are cost and limits visible before a run and recorded after? Does one release move every component, or can versions drift apart? What pages someone when a run stalls? | logs, telemetry and release pipeline config |
| Infrastructure engineer | 9, 12 | Does every cloud object, permission, limit and image the code names have a Terraform line? Are IAM conditions as narrow as the code's real paths, and tested against real conditions? Where is state kept, who can apply, and does CI apply unreviewed? Any long-lived keys? | `terraform-style-guide`, `terraform-test`, `supply-chain-risk-auditor`; the cloud-dependency map from Step 1 |

## Running the passes

- **Standard:** one session does the six passes in the order above, after Step 1 and before scoring.
- **Parallel (owner asks for it, costs six subagents):** one read-only subagent per role, in parallel. Give each:
  the target path, the Step 1 map, this row, the rules header of the skill, and "return at most 15 findings,
  each with file:line, severity and the area number". The main session checks every returned finding against
  the file before it enters the scorecard; an unverified finding is listed as unverified.
- Two roles disagreeing on a score is a finding: record both views and the evidence each used.
