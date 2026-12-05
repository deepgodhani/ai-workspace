# Workspace guide

One page for the whole workspace: what is here, which command or skill does what, and how to ask for it.
Written 2026-12-05. When this page and a tool's `--help` disagree, the tool is right.

## 1. The idea in five lines

- `~/Workspace` is a control plane over independent targets (projects, research topics, agent cases). It is
  not one repository.
- Every task has **one write target**. Everything else is read-only for that task.
- Chats are temporary. State files (`.ai/STATE.md`, `TASKS.md`, `INDEX.md`) and Git are the memory.
- Skills carry the method. `workspace-coach` picks the target and the chain of skills for a request.
- A session asks before any commit, push, cloud call, overwrite or delete.

## 2. A session from start to end

1. Open Claude Code (or Codex, or Kiro) at `~/Workspace`. A routing table prints at session start.
2. Start the message with `/workspace-coach` (short form `/dev`) and the request in plain words.
3. Read the one-line answer: `target <path> · chain: <skill> → <skill>`. Correct it now if it is wrong.
4. Answer the stops (questions, plans to approve, go-aheads).
5. Say `work is done`. That runs the lesson, the retro and the handoff, so the next session starts from
   files.
6. Next time: `/workspace-coach continue <target>`.

One request per message works best. A long session costs more per turn: `bin/session-check` warns at 150
messages; hand off and start fresh.

## 3. Folders

| Folder | Holds | Create with |
|---|---|---|
| `projects/` | independent repositories and project notes | `bin/new-project <name>` |
| `external-projects.txt` | repositories outside the workspace, one `<name> <path>` per line | edit the file |
| `research/topics/` | source-grounded research packs (`REPORT.md`, `CONTEXT.md`, `SOURCES.md`, `GAPS.md`) | `bin/new-research <topic> [url]` |
| `knowledge/` | verified reusable notes; `knowledge/inbox/` for unverified candidates | by hand |
| `agents/` | reusable agents and their cases | `bin/new-agent-case <agent> <case>` |
| `_shared/skills/` | every skill, linked into Claude Code, Codex and Kiro | `_shared/skills/setup-skills.sh` |
| `_shared/templates/`, `_shared/prompts/` | project, research and temp-session templates; start and end prompts | — |
| `tools/` | local infrastructure (`ws`, `local-research`, `gcp-mcp`, `migration-qa`) | — |
| `temp-sessions/` | disposable cross-target work | skill `temp-session` |
| `worktrees/` | Git worktrees made by `orch --write` | `bin/orch` |
| `docs/` | this guide, the migration environment guide, third-party list | — |

## 4. Commands

All of these run from the workspace root. `bin/<name>` is a one-line wrapper around `bin/ws`.

| Command | What it does |
|---|---|
| `bin/workspace-context <target>` | Target type, Git root, instruction chain and startup file sizes, without loading contents |
| `bin/workspace-doctor` | Read-only health check: tools, structure, skills, port registry, research stack, MCP servers |
| `bin/new-project <name>` | New project from the template (never on an existing repository) |
| `bin/new-research <topic> [root-url]` | New research topic |
| `bin/new-agent-case <agent> <case>` | New case for an existing agent |
| `bin/link-skills [--kiro all\|minimal]` | Link `_shared/skills/*` into the three CLIs |
| `_shared/skills/setup-skills.sh` | Check every skill folder (licence, rules header, no pre-approved write tools), then link |
| `_shared/skills/setup-skills.sh upstream` | How far each copied skill is behind its upstream |
| `bin/orch …` | Child sessions scoped to one target (section 5) |
| `bin/token-usage` | Local token and cost summary across the AI CLIs |
| `bin/session-report` | Does context per message grow with session length |
| `bin/session-check [--threshold N]` | Flags sessions long enough to hand off |
| `bin/selftest` | End-to-end check of the framework on a throwaway copy |
| `bin/export-oss [--check]` | Stage, scan and sync the publishable framework; never commits or pushes |
| `bin/configure-firecrawl` | Save an optional Firecrawl key and register its MCP server |
| `make -C tools/ws` / `make -C tools/ws test` | Build `ws` / run its tests |

## 5. Child sessions: `bin/orch`

Work that belongs in a repository's own session runs as a child, and the parent uses its result.

```bash
bin/orch spawn <target> --task "…"            # read-only child
bin/orch spawn <target> --write --task "…"    # edits in a worktree on its own branch
bin/orch spawn <target> --full --task "…"     # keeps the repository's skills and MCP servers
bin/orch list                                 # running and recent children
bin/orch show <id>                            # one child's result
bin/orch diff <id>                            # what a --write child changed
bin/orch resume <id> --task "…"               # continue a child
bin/orch merge <src-id>… --into <id>          # combine children
bin/orch close <id>                           # remove the worktree (asks; --delete-branch optional)
```

- `--cli claude|codex|kiro` picks the CLI; `--budget USD` and `--timeout SEC` cap a run.
- A spawn blocks until the child finishes: run long ones in the background.
- Lean children have no skills and no MCP servers; `--full` gives them both.
- Nothing is merged without the owner's go-ahead: read `orch diff` first.

## 6. Skills

Ask through `/workspace-coach`; it loads the right ones. The list, by step:

| Step | Skill | Use it for |
|---|---|---|
| Entry | `workspace-coach` (`/dev`) | Pick the target, build and run the chain |
| Start | `resume-work` | Continue from the state files |
| Think | `grilling`, `grill-me` | Stress-test an idea, plan or design |
| Think | `to-questionnaire` | Questions only someone else can answer |
| Think | `doubt-driven-development` | A fresh adversarial read before an irreversible decision |
| Plan | `to-tickets` | Break a plan into tickets with blocking edges |
| Plan | `schema-mapping` | Map source schemas to target schemas before pipeline code |
| Build | `karpathy-guidelines` | Every code change; its section 4 is the gate before "done" |
| Build | `terraform-style-guide`, `terraform-test`, `refactor-module` | Infrastructure code |
| Build | `migrating-dbt-project-across-platforms` | Moving a dbt project to another warehouse |
| Build | `bigquery-optimization` | Cost, partitioning, query performance |
| Build | `discover-assets` | Find datasets and tables in a Google Cloud project |
| Migrate | `bigquery-migration-metadata-extractor` | Source metadata and query logs |
| Migrate | `bigquery-migration-sql-translator` | SQL, DDL and procedures to BigQuery (MCP `bqms`) |
| Migrate | `bigquery-migration-data-exporter`, `bigquery-migration-data-loader` | Unload SQL; `bq load` and views |
| Validate | `bigquery-migration-validator` | Schema, aggregate and row checks, source against target |
| Validate | `spec-to-code-compliance` | Code against the document that specifies it |
| Validate | `supply-chain-risk-auditor` | Dependencies before a release |
| Validate | `receiving-code-review` | Acting on review feedback with rigour |
| Diagnose | `gcp-migration-tool-diagnosis` | Whole-tool audit: six role passes, 12-area scorecard |
| Diagnose | `diagnosing-bugs` | One failing, flaky or slow thing |
| Diagnose | `bigquery-troubleshooting` | A failed, slow or expensive BigQuery job |
| Guard | `accidental-data-loss-prevention` | Before any drop, truncate, delete or destroy |
| Research | `local-web-research` | Current external facts, with sources, into a research topic |
| Learn | `compound-learning` | Store a lesson as a test, a rule or a note |
| Learn | `retro` | What in the setup cost this session effort |
| Learn | `writing-for-agents` | Writing a skill, `AGENTS.md`, START prompt or `orch --task` |
| Close | `handoff`, `daily-summary` | End a session; end a day |
| Other | `temp-session` | Disposable work across several targets |

Built into Claude Code: `/code-review` (review a diff, branch or PR), `/simplify`, `/security-review`.
Plugin, project scope: `pr-review-toolkit` (`/pr-review-toolkit:review-pr`; agents `silent-failure-hunter`,
`pr-test-analyzer`, `type-design-analyzer`, `comment-analyzer`, `code-reviewer`, `code-simplifier`).

Skills copied from public repositories are pinned and carry a "Workspace rules" header. The list, the
reasons and how to update one: `_shared/skills/VENDORED.md`.

## 7. Agents (repeatable procedures with cases)

| Agent | Use it for | Start a run |
|---|---|---|
| `agents/repo-auditor` | Read-only audit of any repository: dependencies, doc-versus-code drift, unused code, test gaps | `bin/new-agent-case repo-auditor <case>` then follow `agents/repo-auditor/AGENTS.md` |
| `agents/pipeline-triage` | A failing scheduled or async job: timeline, cause, blast radius, proposed fix (diagnosis only) | `bin/new-agent-case pipeline-triage <case>` |
| `agents/warehouse-migration-translator` | Plan and translate a Snowflake or Databricks workload onto BigQuery and Dataproc | see its `AGENTS.md` |

Reuse an agent; a new run is a new case.

## 8. Tools

**Local web research** (`tools/local-research`, no paid API):

```bash
tools/local-research/bin/setup      # once
tools/local-research/bin/start      # start SearXNG
tools/local-research/bin/status
tools/local-research/bin/search "query"
tools/local-research/bin/crawl "https://…" --output raw/page.md
tools/local-research/bin/research "question" --output "$PWD" --max-pages 5
tools/local-research/bin/stop
```

Normally you do not run these yourself: ask `research <question> into topic <name>` and the skill does.

**Google-managed MCP servers** (`tools/gcp-mcp`, config in `.mcp.json`):

| Server | Use | Note |
|---|---|---|
| `bqms` | Translate SQL to BigQuery, explain a translation, DDL suggestions, lineage | free; output is unvalidated, dry-run it |
| `bigquery` | Datasets, schemas, dry-runs, queries | billed; `execute_sql` always asks |
| `google-docs` | Search current Google developer docs | needs the Developer Knowledge API enabled |

Auth is your own `gcloud` login through `tools/gcp-mcp/headers.sh`; project from `GCP_MCP_PROJECT` or the
active `gcloud` project. Approve the servers once in a new session. Setup: `tools/gcp-mcp/README.md`.

**Offline SQL check** (`tools/migration-qa`):

```bash
uv sync --project tools/migration-qa
uv run --project tools/migration-qa python tools/migration-qa/sqlcheck.py path/to/*.sql --show
```

Per statement: parses in the source dialect or not, tables read, and whether the transpile parses in the
target dialect. `--read` and `--write` set the dialects (default `snowflake` to `bigquery`).

**Other MCP servers** registered for the user: Playwright and Chrome DevTools (browser checks), Firecrawl
(optional, paid fallback for research).

## 9. What to say

| You want | Say |
|---|---|
| Pick up where you stopped | `/workspace-coach continue <target>` |
| Think an idea through | `/workspace-coach grill me on <idea>` |
| Plan a feature | `/workspace-coach plan <feature> in <target>` |
| Build it | `/workspace-coach build <ticket or slice> in <target>` |
| Fix something broken | `/workspace-coach <what fails, where, since when>` |
| Review a branch | `/code-review`, or `/pr-review-toolkit:review-pr` |
| Check code against a spec | `/workspace-coach does <target> do what <doc> says` |
| Research something current | `/workspace-coach research <question> into topic <name>` |
| Audit a repository | `/workspace-coach audit <repo> with repo-auditor` |
| Diagnose the migration tool | `/workspace-coach diagnose <target>, offline mode only` (add `parallel role passes` for one reviewer per role) |
| Translate SQL | `/workspace-coach translate <file> from Snowflake to BigQuery, then dry-run it` |
| Check SQL without the cloud | `/workspace-coach run sqlcheck on <folder>` |
| Prove tables match | `/workspace-coach validate <tables>: schema and aggregates; show the config first` |
| Decide on a source change | `/workspace-coach does <change> fit the source-change policy` |
| Run work in a repository's own session | `/workspace-coach spawn a child on <target> to <task>` |
| Finish | `work is done` |
| See the cost | `bin/token-usage`, `bin/session-check` |

Migration work in detail: `docs/MIGRATION-DEV-ENVIRONMENT.md`.

## 10. Rules a session keeps

- One write target; Git only as `git -C <repo>`; the workspace root is never a build or Git target.
- Small context: state and index first, search before opening a file over 20 KB.
- Owner's go-ahead before commit, push, branch or PR changes, live cloud or paid calls (cost named),
  overwrites and deletes.
- "Done" needs the gate in `karpathy-guidelines` section 4 and names the mode it was checked in. A check
  that did not run is reported as "not run".
- Source systems of a migration: `_shared/skills/workspace-coach/references/source-change-policy.md`.
- Secrets stay in ignored environment files or the process environment.

## 11. When something is off

| Symptom | Do |
|---|---|
| A skill is not listed | `_shared/skills/setup-skills.sh`, then a new session |
| `bin/ws` missing or old | `make -C tools/ws` |
| Unsure what is broken | `bin/workspace-doctor` |
| An MCP server shows a sign-in or "dynamic client registration" error | the header helper did not run: check `gcloud auth login`, the path in `.mcp.json`, then restart the session |
| Research search fails | `tools/local-research/bin/status`, then `bin/start` |
| The session got slow or expensive | `work is done`, then a fresh session |
| A target does not resolve | `bin/workspace-context <target>`; for an outside repository add it to `external-projects.txt` |

## 12. First run on a new machine

```bash
make -C tools/ws
_shared/skills/setup-skills.sh
bin/workspace-doctor
uv sync --project tools/migration-qa
```

Then `tools/gcp-mcp/README.md` for the MCP servers and `tools/local-research/bin/setup` for research.
