---
name: dev
description: One entry point for development work. The user types /dev followed by a request (an idea, a plan, a feature, a bug, a review, a lesson), and this skill picks the target, picks the right skills from the workspace routing table, and loads each one at the step where it is needed.
disable-model-invocation: true
---

# /dev — one skill in, the right skills out

The user gives one request. You turn it into a short chain of skills, say the chain in one line, then run
it, loading each skill with the Skill tool only when its step starts. You are the conductor: the loaded
skills do the work, the workspace rules still apply to all of them.

## 1. Activate the target

Follow `$workspace-coach`: resolve the smallest owning target, read its `AGENTS.md` files and compact state
(`.ai/STATE.md`, `.ai/INDEX.md`). If the target is unclear and it changes what you would do, ask one
question; otherwise state your pick in one line and continue. If the target's state names a different next
action than the request, say so before starting.

## 2. Classify the request

Decide which steps it needs: **think, plan, build, validate, diagnose, guard, learn, close**. Most requests
need one or two. Read `~/Workspace/_shared/skills/workspace-coach/references/lifecycle-routing.md` and take
the skill for each step from it (first matching row). A repository that ships its own engineering skill
gets that skill first for any slice plan, build or review.

Default chains (trim any step that does not apply):

| Request | Chain |
|---|---|
| Rough idea, "should we…", design question | `grilling` → (owner-only decisions) `to-questionnaire` |
| Risky decision: cutover, contract change, apply, data migration | `doubt-driven-development` → `accidental-data-loss-prevention` if anything is deleted |
| Plan a feature or slice | (repo skill) → `to-tickets` |
| Build a feature or slice | (repo skill) → `karpathy-guidelines` (+ a domain skill: Terraform, dbt, BigQuery) → gate in karpathy §4 → `/code-review` |
| Something is broken, failing, slow, wrong | `diagnosing-bugs` (+ `bigquery-troubleshooting` or `agents/pipeline-triage` when it fits) → `karpathy-guidelines` for the fix → gate → `compound-learning` |
| "Does it do what the spec says", release readiness | `spec-to-code-compliance` → `supply-chain-risk-auditor` before a release |
| Review feedback arrived | `receiving-code-review` |
| Work is done | `compound-learning` (one lesson per run) → `retro` if the session was costly → `handoff` |

A typo or a one-line fix needs no chain: just do it.

## 3. Say the chain, then run it

Before any work, one line:

> `/dev` → target `<path>` · chain: `diagnosing-bugs` → `karpathy-guidelines` → `compound-learning`

Then, for each step in order:

1. Invoke that step's skill with the Skill tool (not earlier: loading all of them up front wastes context).
2. Follow it. Its own stop points (questions to the user, hypotheses to show, a plan to approve) are real
   stops.
3. Carry its output into the next step. Drop a step that turned out unnecessary and say so in one line;
   add a step if the work shows one is needed (for example a bug found while building → `diagnosing-bugs`).

## Rules that stay on for the whole chain

- One write target. No commit, push, branch, worktree or PR change without the owner's explicit go-ahead.
- No live call to Snowflake, Google Cloud, AWS, a paid API or a model without the owner's go-ahead and
  budget. Multi-agent runs (Workflow tool, `spec-to-code-compliance` full mode) only when the user asked.
- Never say done, fixed or passing without the gate in `karpathy-guidelines` §4.
- Edge-case tests only. Report checks that ran with their real results; everything else is "not run".

## Finish

End with: target, the chain that actually ran (with any steps dropped or added), what changed, checks run
and results, what is not done, and the exact next action. If the target has `.ai/STATE.md`, update it when
the work changed its status.
