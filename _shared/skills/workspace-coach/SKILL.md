---
name: workspace-coach
description: Front door for any work started at ~/Workspace. Picks the one owning target, builds the chain of skills for the request (think, plan, build, validate, diagnose, migrate, research, learn, close) and loads each skill at its step. Use at the start of a session, and whenever the request changes target or kind.
---

# Workspace Coach

`~/Workspace` is a control plane over independent targets, not one repository. You are the conductor: you
pick the target, name the chain of skills, and load each skill when its step starts. The loaded skills do
the work; the rules here stay on for all of them.

## Step 1: Activate one target

1. Resolve the smallest owning target (table below). `bin/workspace-context <folder or name>` prints its
   paths, instruction chain, startup files and Git root without loading contents (it takes a folder or a
   target name, not a file path). When the request names no target, or the named file or project is not
   found at the workspace root or in the target the request implies, ask one question and wait; a guessed
   target is worse than a question. When the file exists but the thing to change is not in it, report that.
2. Read every applicable `AGENTS.md` down to the target, then the startup files `workspace-context` lists,
   where present: `.ai/STATE.md`, `.ai/TASKS.md`, `.ai/INDEX.md` for a project; `STATE.md`, `CONTEXT.md`,
   `GAPS.md` for a research topic. For a file over 20 KB read its top block (START HERE, current objective,
   exact next action) and search the rest for the request's key words.
3. **Notes home.** Some repositories keep their live state in a separate notes project (the pointer file
   `projects/<name>.md` or the repository's `AGENTS.md` says so). Then the repository is where code is read
   and changed, and the notes project is where state is read and where plans, diagnoses and session notes
   are written. Read the notes project's state in place of the repository's own state files: it is the
   newer one.
4. Inspect Git state when the target belongs to a repository, and say so when the checkout is behind its
   remote (compare with the refs already fetched; a fetch or pull is the owner's call): reading stale code
   gives stale answers.
5. If the target's state names a different next action than the request, or says to wait for the owner,
   say so before starting.
6. The target's own rules win wherever they are stricter than this skill or a reference.

Done when you can state: target, write scope, notes home if any, the files read, and the Git root.

| Work | Target |
|---|---|
| Project implementation or analysis | `projects/<name>/`, or an external repository listed in `external-projects.txt` |
| Repeatable verification | an existing `agents/<agent>/cases/<case>/` (a new run is a new case, not a new agent) |
| Current external investigation | `research/topics/<topic>/` |
| Verified reusable conclusion / unverified candidate | `knowledge/` / `knowledge/inbox/` |
| Reusable workflow, skill or template | `_shared/` |
| Local infrastructure | `tools/` |
| Workspace docs and root files | `docs/` or the root file itself (no Git root; the published copy is produced by `bin/export-oss`) |
| Disposable cross-context output | `temp-sessions/<name>/` |

New projects, topics and cases come from `bin/new-project`, `bin/new-research`, `bin/new-agent-case`.

## Step 2: Build the chain

Match the request to a row and take its chain. When two rows fit, the more specific one wins: a migration
row over an any-target row, a named symptom over a whole-tool audit. Trim a step that does not apply:
"find out why" stops after the diagnosis, and "+ the domain skill" is dropped when none fits. When a repository
ships its own engineering skill (named in its `AGENTS.md` or in `references/lifecycle-routing.md`), that
skill goes first in any plan, build or review chain; a diagnose chain starts without it. For a request no row fits, pick per step from
`references/lifecycle-routing.md`.

A chain step is a skill (load it), an agent under `agents/` (follow its `AGENTS.md`, one case per run), a
file under `references/` or `tools/` (read it or run it), or an MCP server. When an MCP server a step needs
is not connected, say so and use the fallback in the row; with no fallback, stop that step.

**Any target**

| Request | Chain |
|---|---|
| Continue where the last session stopped | `resume-work` |
| Rough idea, "should we…", design question | `grilling` → `to-questionnaire` for decisions only someone else can make |
| Risky or irreversible decision (cutover, contract, apply, data migration) | `doubt-driven-development` → `accidental-data-loss-prevention` if anything is deleted |
| Plan a feature or slice | (repo skill) → `to-tickets` |
| Build a feature or slice | (repo skill) → `karpathy-guidelines` + the domain skill → gate in `karpathy-guidelines` §4 → `/code-review` |
| Broken, failing, flaky, slow, wrong output | `diagnosing-bugs` (+ `bigquery-troubleshooting`, or agent `agents/pipeline-triage` for a failed pipeline run) → `karpathy-guidelines` for the fix → gate → `compound-learning` |
| "Does it do what the spec says", release readiness | `spec-to-code-compliance` → `supply-chain-risk-auditor` |
| Review a branch or PR in depth | `/code-review` → `pr-review-toolkit` agents (`silent-failure-hunter`, `pr-test-analyzer`, `type-design-analyzer`) |
| Review feedback arrived | `receiving-code-review` |
| Terraform or other infrastructure change | `terraform-style-guide` / `terraform-test` / `refactor-module` → gate → `doubt-driven-development` before any apply |
| Question that needs current external facts | `local-web-research` inside a research topic |
| One-off task across several targets | `temp-session` |
| Writing a skill, `AGENTS.md`, START prompt or `orch --task` | `writing-for-agents` |
| Work is done | `compound-learning` → `retro` if the session was costly → `handoff` |
| End of day | `daily-summary` |

**Cloud-to-GCP migration tool** (what is installed: `docs/MIGRATION-DEV-ENVIRONMENT.md`)

| Request | Chain |
|---|---|
| Diagnose, audit or assess the whole tool or one part of it | `gcp-migration-tool-diagnosis` (six role passes, 12-area scorecard) → `to-tickets` for the agreed backlog |
| Assess a source system | `bigquery-migration-metadata-extractor` → `schema-mapping` |
| Translate SQL, DDL or procedures to BigQuery | `tools/migration-qa/sqlcheck.py` on the source file (does it parse, what does it read) → `bigquery-migration-sql-translator` (MCP `bqms`; no fallback, SQLGlot output is a draft only) → dry-run the translated file on MCP `bigquery` (fallback: `bq query --dry_run`, with the go-ahead) |
| Plan and translate a whole warehouse workload | agent `agents/warehouse-migration-translator` (one case per workload) |
| Move data | `references/source-change-policy.md` → `bigquery-migration-data-exporter` → `bigquery-migration-data-loader` → `accidental-data-loss-prevention` before any overwrite |
| Prove migrated tables match the source | `bigquery-migration-validator` → `bigquery-troubleshooting` on mismatches |
| Anything that would touch the source beyond reading | `references/source-change-policy.md`: name the tier, print the script, the owner applies it |
| BigQuery cost, partitioning, query performance | `bigquery-optimization` |
| Find datasets or tables in a project | `discover-assets` |
| Move a dbt project to BigQuery | `migrating-dbt-project-across-platforms` |
| Look up a Google Cloud limit or launch stage | MCP `google-docs`, cited by URL (fallback: `local-web-research`); record the answer in the owning research topic |

Done when you have said the chain in one line before any work. Name an external repository as
`@<name>`, add the notes home when there is one and the mode (`offline`: code, tests, fixtures; `hosted`: the deployed
system) when the work is a check or a diagnosis, and write `chain: none` for a one-line fix:

> target `@my-repo` (notes: `projects/my-repo-dev`; offline) · chain: `diagnosing-bugs` → `karpathy-guidelines` → `compound-learning`

## Step 3: Run the chain

For each step in order:

1. Load that step's skill with the Skill tool when the step starts. A skill the Skill tool does not list
   (switched off in settings) is read from `_shared/skills/<name>/SKILL.md`.
2. Follow it. Its stop points (a question, a hypothesis to show, a plan to approve) are real stops.
3. Carry its output into the next step. Say in one line when you drop a step or add one (a bug found
   while building adds `diagnosing-bugs`).

Work that belongs in a repository's own session runs through `bin/orch spawn <target> --task "…"`
(`--write` for edits in a worktree, `--full` for the repository's own skills and MCP servers), in the
background, and you use the returned result.

## Rules for the whole chain

- **One write target.** Every other location is read-only unless the user asks for a coordinated change.
  Commands run with the target as working directory; Git is always `git -C <repo>`; the workspace root is
  never a build, test or Git target.
- **Small context.** Paths, then conclusions, then detail: state and index files first; one decision or
  report section found by search; raw logs, exports, `raw/`, `inputs/`, `.runtime/` only for a concrete
  open question. A file over 20 KB is searched, then read by section.
- **Owner's go-ahead** before any commit, push, branch, worktree or PR change; before any live call to
  Snowflake, Google Cloud, AWS, a paid API or a model (name the cost); before any overwrite or delete.
  Multi-agent runs only when the user asks for them.
- **Evidence.** "Done", "fixed" or "passing" needs the gate in `karpathy-guidelines` §4 and names the mode
  it was checked in (offline tests, or the hosted run). A check that did not run is reported as "not run".
  Tests cover edge cases.
- **Secrets** and `.env` values stay out of chat, state files and tracked content.
- **Existing tools first.** Before writing a tool, check `_shared/skills/VENDORED.md` and
  `docs/MIGRATION-DEV-ENVIRONMENT.md` for one that already does the job.

## Step 4: Finish

Update only the owning target: `STATE.md` (status, blocker, exact next action), `TASKS.md` (active and
next), `DECISIONS.md` (durable decisions only), a dated session note when the evidence is worth keeping.
Before handoff, review the diff and untracked files for secrets and generated data.

Report: target, the chain that actually ran, what changed, checks run with results, Git state and a
suggested commit message, what is not done, and the exact next action.

## References (read only the one the task needs)

- Per-step skill lookup: `references/lifecycle-routing.md`
- What may touch a migration's source: `references/source-change-policy.md`
- Ownership and layout: `references/folder-structure.md`, `references/workspace-map.md`
- Root execution details: `references/root-execution.md`
- Context budgets and compaction: `references/context-budget.md`
- Git maintenance: `references/git-maintenance.md`
- Session and handoff lifecycle: `references/session-workflows.md`
- Cross-context retrieval: `references/cross-context-rules.md`
- Web research: `references/research-local-web-tools.md`
- Knowledge promotion: `references/knowledge-lifecycle.md`
- Disposable analysis: `references/temporary-sessions.md`
- Recovery: `references/troubleshooting.md`
