# Vendored skills

Skills copied from public repositories, pinned to a commit and adapted to the
workspace rules. Chosen in `research/topics/coach-skills-dev-lifecycle/REPORT.md`
(2026-11-21). Which skill to use when: `workspace-coach/references/lifecycle-routing.md`.

Setup (check every skill folder, then link into Claude Code, Codex and Kiro):

```bash
~/Workspace/_shared/skills/setup-skills.sh
```

| Step | Skill | Upstream | Licence |
|---|---|---|---|
| Think | `to-questionnaire` | mattpocock/skills | MIT |
| Think | `doubt-driven-development` | addyosmani/agent-skills | MIT |
| Plan | `to-tickets` | mattpocock/skills | MIT |
| Plan | `schema-mapping` | GoogleCloudPlatform/data-agent-kit-plugin | Apache-2.0 |
| Build | `terraform-test`, `terraform-style-guide`, `refactor-module` | hashicorp/agent-skills | MPL-2.0 |
| Build | `migrating-dbt-project-across-platforms` | dbt-labs/dbt-agent-skills | Apache-2.0 |
| Build | `bigquery-optimization`, `discover-assets` | GoogleCloudPlatform/data-agent-kit-plugin | Apache-2.0 |
| Validate | `spec-to-code-compliance`, `supply-chain-risk-auditor` | trailofbits/skills | CC-BY-SA-4.0 |
| Validate | `receiving-code-review` | obra/superpowers | MIT |
| Validate | verification gate (merged into `karpathy-guidelines` §4) | obra/superpowers | MIT |
| Diagnose | `diagnosing-bugs` | mattpocock/skills | MIT |
| Diagnose | `bigquery-troubleshooting` | GoogleCloudPlatform/data-agent-kit-plugin | Apache-2.0 |
| Build | `bigquery-migration-sql-translator`, `bigquery-migration-metadata-extractor`, `bigquery-migration-data-exporter`, `bigquery-migration-data-loader` | google/skills | Apache-2.0 |
| Validate | `bigquery-migration-validator` | google/skills | Apache-2.0 |
| Guard | `accidental-data-loss-prevention` | GoogleCloudPlatform/data-agent-kit-plugin | Apache-2.0 |
| Learn | `compound-learning` (rewritten from `ce-compound`) | EveryInc/compound-engineering-plugin | MIT |
| Learn | `retro`, `writing-for-agents` | mattpocock/skills | MIT |

Earlier vendored: `grilling`, `grill-me` (mattpocock/skills, MIT).

Not taken: Snowflake-Labs `messy-migration-validation` (no licence: ideas only),
Trail of Bits `second-opinion` (sends code to other providers' CLIs).
google/skills `dbt-sf-to-bq-translator` (deletes bucket prefixes unprompted, stamps a Google copyright
header on output files; revisit when dbt is in scope), `managed-airflow-migrations` (Airflow version
upgrades, not source-to-GCP).

## Why copy instead of installing plugins

The open-source skills are used; they are copied, not installed, for four reasons:

1. **Every agent gets them.** A Claude Code plugin loads only in Claude Code. A copied skill is linked into
   Claude Code, Codex and Kiro, so `orch` children have it too.
2. **They are read first.** The December 2026 read of five Google skills found usage tagging on every
   command, unprompted bucket deletes, a default service account with project-wide editor roles and a
   password passed on a command line. The 'Workspace rules' header gates each of those.
3. **Context cost.** Every enabled skill adds its description to every turn. A pack brings dozens; a copy
   brings the one that is needed.
4. **Process conflicts.** Some packs mandate their own process (always-TDD, auto-commit) against the
   workspace rules.

Install a plugin when it brings something a copied skill cannot: subagents, hooks or an MCP server from a
first-party publisher. Installed at project scope: `pr-review-toolkit@claude-plugins-official` (review
subagents). MCP servers are configured directly in `.mcp.json` (`tools/gcp-mcp/README.md`).

The public export (`bin/export-oss`) leaves vendored folders out; this table and each pin are how another
workspace re-creates them.

## Rules for every vendored skill

- `SOURCE.md` names the pinned commit, the files copied and every change; `LICENSE` is the upstream one.
- A "Workspace rules" section near the top overrides the upstream text.
- `allowed-tools` never pre-approves Bash, Write, Edit or Workflow (the setup check fails otherwise).
- Scripts are read before they are vendored. A pack is installed as a plugin only under the rule in
  "Why copy instead of installing plugins".

## Updating one

1. `setup-skills.sh upstream` lists how many files changed upstream since each pin.
2. Download the new commit to a scratch folder, read the diff in full, and re-apply the workspace changes
   listed in that skill's `SOURCE.md`.
3. Update `SOURCE.md` (commit, date, changes), then run `setup-skills.sh`.
