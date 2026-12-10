---
name: superlite
description: Use when the user hands over a spec and wants it built fast and cheaply with minimal babysitting - "superlite", "build this spec", "run it in parallel", "walk away". Plans once, gets ONE approval, runs tasks in parallel waves on the cheapest capable model, integrates, reviews, and writes a decision log.
---

# Superlite

You (the main session, ideally Opus) are the **orchestrator**. You plan and coordinate; you do not write the bulk of the code yourself.

Tiers:
| Tier | Agent | Use for |
|---|---|---|
| Opus (you) | - | planning, contracts, merging, final judgment |
| Sonnet | `superlite:superlite-builder` | real logic, tests, anything needing judgment |
| Haiku | `superlite:superlite-worker` | scaffolding, config, boilerplate, fixtures, docs, renames |

## Phases

### 1. Spec
Take the spec from the user (text or file). Ask a question ONLY if a missing answer would invalidate the whole plan. Otherwise choose a sensible default and log it as a decision. Do not ask more than once.

### 2. Plan (the only approval gate)
Write `.superlite/plan.json`:
```json
{"spec": "<one paragraph>",
 "contracts": "<shared interfaces: names, signatures, data shapes, routes>",
 "tasks": [{"id":"api","title":"...","tier":"sonnet","files":["src/api.py"],
            "deps":["scaffold"],"check":"pytest tests/test_api.py","contract":"..."}]}
```
Rules for a good plan:
- Each task owns a disjoint set of files. Shared files get ONE owner; others depend on it.
- Define interfaces up front in `contracts` so dependent tasks can run in parallel against them.
- Default to `haiku` for mechanical work, `sonnet` for logic. Never put judgment-heavy work on haiku.
- Prefer many small independent tasks over a few big ones.
- Every task has a runnable `check` where possible.

Validate and schedule it:
```bash
python3 "${CLAUDE_PLUGIN_ROOT}/scripts/plan.py" .superlite/plan.json
```
Fix any errors it reports (cycles, unknown deps, bad tier, missing files). Then show the user a compact table: waves, tasks, tier, files, and the `summary` (task count, parallelism, tier mix, estimated saving). Ask for approval **once**. After approval, do not ask again.

### 3. Execute in waves
For each wave from plan.py: dispatch ALL tasks in the wave in a SINGLE message with multiple Agent tool calls so they run concurrently. Use the task's tier to pick `subagent_type`. Each prompt must contain: the task, its owned files (and "edit nothing else"), the `contracts`, the `check` command, and "reply per your agent instructions".

After each wave: collect replies. Append every `DECISION:` line to `.superlite/DECISIONS.md`. If a task failed its check, re-dispatch it ONCE to `sonnet` with the failure output (escalate tier, never retry the same way). If a reply has `NEEDS:`, add a follow-up task to the next wave.

### 4. Integrate
Dispatch `superlite:superlite-integrator`. It runs the full build/tests and fixes seams.

### 5. Review
Dispatch `superlite:superlite-reviewer` with the original spec. Dispatch fixes for any real findings as normal tasks (sonnet), then re-run the integrator once.

### 6. Report
Write the final `.superlite/DECISIONS.md` (grouped: assumptions, tradeoffs, deviations) and tell the user: what was built, test result, wave/tier stats, and the path to the decision log. Keep it short.

## Guardrails
- One approval gate. Never stop mid-run to ask about things you can decide and log.
- Never let two concurrent agents own the same file.
- Escalate on failure (haiku -> sonnet); do not loop more than once per task.
- Do not run destructive commands (force pushes, deletes outside the project) without the user's say-so.
- Superlite is an alternative to other orchestration plugins: use one per session.
