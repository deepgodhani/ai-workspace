---
name: karpathy-guidelines
description: Coding discipline that prevents common LLM mistakes - silent assumptions, overbuilt code, drive-by edits, and unverified "done". Use when writing, changing, reviewing, or refactoring code in any workspace project or external repository, and when writing the --task for an orch child that will change code.
license: MIT
---

# Karpathy Guidelines (workspace edition)

Four rules for code changes. Adapted from
[multica-ai/andrej-karpathy-skills](https://github.com/multica-ai/andrej-karpathy-skills)
(MIT), which is based on
[Andrej Karpathy's notes](https://x.com/karpathy/status/2015883857489522876)
on LLM coding pitfalls. This edition adds the workspace rules: one write
target, edge-case tests, and no claims for checks that did not run.

For a typo or an obvious one-line fix, use judgment. Do not run a ceremony.

## 1. Think before coding

**Do not guess silently. Do not hide confusion.**

- Ask only when the answer changes what you build. Otherwise write the
  assumption in one line and continue.
- When the request can mean two different things, say both and say which
  one you chose.
- When the request disagrees with the code, the target's `STATE.md`, or a
  recorded decision, stop and report the conflict. Do not pick one quietly.
- When a simpler way exists, say so before you build the complex one.
- Read the code that you will change, and the code that calls it, before you
  edit. A file name is not evidence of what the file does.

## 2. Simplicity first

**Write the smallest code that solves the stated problem.**

- No features, options, or configuration that the user did not ask for.
- No abstraction for code that has one caller.
- No error handling for cases that cannot occur. Do handle the failures that
  can occur, and make them fail closed.
- Reuse what exists: a `bin/` script, a `ws` command, a project helper.
  Search before you add a new one.
- When 200 lines could be 50, rewrite it.

Test: would a senior engineer call this overbuilt? If yes, cut it.

## 3. Surgical changes

**Every changed line must trace to the request.**

- Edit only inside the activated write target. Other folders are read-only.
- Do not reformat, rename, re-comment, or refactor nearby code that works.
- Match the existing style, even when you prefer another style.
- Remove only the imports, variables, and functions that your own change
  made unused.
- When you see an unrelated bug or dead code, record it in the handoff or
  the final message. Do not fix it in this change.
- Before handoff, read the diff. Remove any line that does not trace to the
  request.

## 4. Goal-driven execution

**Turn the task into checks that you can run, then loop until they pass.**

| Request | Goal |
|---|---|
| "Fix the bug" | A test or command that reproduces it fails before and passes after |
| "Add validation" | Edge-case inputs are rejected; valid input still works |
| "Refactor X" | The same checks pass before and after |

For multi-step work, write the plan with a check for each step:

```
1. <step> -> check: <command or observable result>
2. <step> -> check: <command or observable result>
```

- Test edge cases, boundaries, fail-closed rules, and past failures. Do not
  write one test per row or per handler, and do not add mutation checks.
- Run the smallest check that proves the change. Run the full suite only
  when the task or the repository asks for it.
- Report only the checks that you ran, with their real results. A check that
  did not run is "not run", never "passed".
- Live systems, cloud spend, deploys, and production data need the user's
  approval first. Offline checks do not prove live behavior. Say which kind
  of check you ran.

### Gate before any "done", "fixed" or "passing"

From superpowers `verification-before-completion` (MIT, obra/superpowers
@22f0b463e7a5). Before claiming a status:

1. **Identify** the command that proves the claim.
2. **Run** it fully and freshly in this turn. An earlier run, a partial run,
   or a subagent's report does not count.
3. **Read** the whole output: exit code, failure and skip counts.
4. **Verify** that the output supports the exact claim.
5. **Only then** state the claim, with the evidence. Otherwise state what
   the output actually shows.

Stop and run the check when you notice yourself writing "should work",
"probably", "looks good", or feeling done before a command has run.

## Orch child tasks

When you write `bin/orch spawn <target> --task "..."` for code work, put
these items in the task: the goal as checks (rule 4), the write scope
(rule 3), and "edge-case tests only; report any unrelated findings, do not
fix them".

## Signs that the rules work

- Diffs contain only the requested change.
- Questions come before the code, not after a wrong build.
- First versions are small and need no simplification pass.
- Every "done" comes with the check that proves it.
