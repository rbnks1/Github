---
name: harness-refine
description: Make Claude Code learn from its own runs on a task. Runs the task, proposes edits to the harness (instructions, checklists, scripts, tool usage), probes each edit with a fresh run, composes the edits that helped, picks the best output blind, and saves lessons for next time. Use when the user says "refine the harness", "learn from this run", "self-improve on this task", "harness2 loop", or wants a repeated task done better without changing the model.
---

# Harness refine: Run → Propose → Probe → Compose → Select → Reflect

This is the loop from Google Research's Harness² paper ("Recursive Agent Harnessing for an Open World"), adapted for Claude Code. The model stays the same; you improve the **harness** around it: the task prompt, a checklist, helper scripts, which tools to use and how, and remembered lessons.

Two things matter most:
1. **No answer key is needed.** You decide by comparing runs against each other, using evidence in their traces and outputs.
2. **Refinement can make things worse.** The base output always stays a candidate in Select, and the final pick is made blind.

## Inputs

- `TASK`: what to do, plus where its input files are.
- `K`: number of edits to propose and probe (default 2, max 4; each one costs a full run).
- Optional `RUBRIC`: what a good result looks like. If none is given, write one in step 0 **before** any run.

## Workspace

Everything lives in `.harness-refine/` at the project root:

```
.harness-refine/
  LESSONS.md                 # carried between tasks (harnessing-level recursion)
  <slug>/
    rubric.md
    harness/base.md          # starting harness: task prompt + rules the executor follows
    harness/edit-1.md ...    # base + one edit each
    harness/final.md         # base + composed edits
    runs/base/  runs/edit-1/  ...  runs/final/   # outputs + trace.md for each run
    ledger.jsonl             # one line per run, written by scripts/ledger.py
    report.md
```

Record each run with:
`python3 .claude/skills/harness-refine/scripts/ledger.py add <slug> <run> --score <0-10> --note "<one line>"`.
Print the table with `python3 .claude/skills/harness-refine/scripts/ledger.py show <slug>`.

## Step 0: Set up

1. Read `.harness-refine/LESSONS.md` if it exists. Lessons tagged `[invariant]` go into the base harness. Add `[domain:<x>]` lessons only when `<x>` matches this task.
2. Write `rubric.md`: 4 to 8 checkable criteria. Each one names something you can verify from the output or trace: a file exists, numbers reconcile, tests pass, every requirement is covered, there are no unhandled errors in the trace. No criterion may depend on knowing the correct answer.
3. Write `harness/base.md`: the task, the rules, the tools to use, and the output location (`runs/<name>/`). If the task already has a skill or CLAUDE.md section, copy the relevant part in. **Never edit the user's real CLAUDE.md or skills during the loop.**

## Step 1: Run

Run `base.md` once. Each run is an independent executor, so it can't see other runs' outputs:
- Preferred: start one `general-purpose` subagent per run, with the harness file as its whole prompt, and have it write outputs plus a `trace.md` to `runs/<name>/`. A `trace.md` holds the commands it ran, errors it hit, assumptions it made, and checks it did.
- Fallback when subagents aren't available: do the runs yourself one after another, and before each one, don't look at the outputs from earlier runs.

Score the run against the rubric and add it to the ledger.

## Step 2: Propose

Read `runs/base/trace.md` and the outputs. Find where the run struggled: wrong tool, skipped requirement, unchecked assumption, repeated failure, fragile script, missing verification. Then write `K` edits, each to `harness/edit-i.md`, as a copy of base plus **one** change. For each edit, record:
- **Component**: instructions, checklist, script, tool policy, memory, or output format.
- **Kind**: `invariant` (would help any task) or `domain` (specific to this kind of task).
- **Evidence**: the line in the trace that motivated it.
- **Prediction**: which rubric criteria should improve.

Prefer edits that add a verification step or fix a script over edits that only reword instructions.

## Step 3: Probe

Run each `edit-i.md` as its own fresh executor (parallel subagents when possible), each into `runs/edit-i/`. Score each run and add it to the ledger. Compare each probe with base, criterion by criterion, and mark each edit **helped**, **neutral**, or **hurt**, with one line of evidence. A prediction that didn't come true counts as neutral, even if the score went up for another reason.

## Step 4: Compose

Write `harness/final.md`: base plus every **helped** edit. If two helped edits conflict, keep the one with stronger evidence. Drop neutral and hurt edits, and note why.

## Step 5: Select

Run `final.md` into `runs/final/` and score it. Then pick the output to deliver **blind**:
1. Copy the candidate outputs (base, the best probe, final) into anonymous folders `A/`, `B/`, `C/` in a random order. Keep the key in `select-key.txt` and don't read it until you've decided.
2. Have a fresh subagent with no loop context compare A/B/C against `rubric.md` and return a ranking with reasons. If subagents aren't available, compare them yourself, criterion by criterion, using only the files.
3. Deliver the winner. If base wins, say so plainly: the refinement didn't help this time.

## Step 6: Reflect

Append 1 to 3 lessons to `.harness-refine/LESSONS.md`, each one line, tagged and dated:

```
- [invariant] 2026-12-06 Recompute totals from the source rows before reporting them. (ledger-totals: helped +3)
- [domain:spreadsheets] 2026-12-06 Read every sheet, not only the first. (q3-audit: helped +2)
```

Add only lessons that came from an edit marked **helped**. Remove or reword a lesson if a later task shows it hurt.

Write `report.md`: the ledger table, each edit's verdict and evidence, which output was delivered and why, and the lessons added. Give the user a short summary and the path to the report. If an edit is worth keeping permanently, **offer** it as a diff to their CLAUDE.md or skill. Don't apply it unless they say yes.

## Budget

A loop with K edits takes K+2 executor runs, plus a judge. With K=2 that's 4 runs. Before you start, tell the user how many runs that is, then go ahead unless they asked to confirm costs first.
