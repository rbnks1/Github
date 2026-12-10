# Superlite

A Claude Code plugin for building from a spec fast and cheaply: **one spec, one approval, then walk away.**

- **Plan once.** The orchestrator (Opus) turns your spec into a task graph with file ownership and shared contracts, validated by `scripts/plan.py` (no cycles, no two agents on one file).
- **Parallel waves.** Independent tasks run at the same time (up to 18 per wave by default).
- **Cheapest capable model.** Opus orchestrates, Sonnet builds and reviews, Haiku does grunt work.
- **Integrate, review, log.** An integrator checks the seams, a reviewer checks the result against your spec, and every judgment call lands in `.superlite/DECISIONS.md`.

## Install

```
/plugin marketplace add rbnks1/Github
/plugin install superlite@rbnks1-plugins
```

## Use

```
/superlite Build a CLI todo app in Python with add/list/done, JSON storage, and tests
```
or point it at a spec file: `/superlite ./SPEC.md`.

It works alongside other plugins (e.g. Superpowers); pick one per session.

## What's in the box

| Path | Purpose |
|---|---|
| `skills/superlite/SKILL.md` | The orchestration workflow |
| `agents/superlite-worker.md` | Haiku, mechanical tasks |
| `agents/superlite-builder.md` | Sonnet, real implementation |
| `agents/superlite-integrator.md` | Sonnet, build + seam fixes |
| `agents/superlite-reviewer.md` | Sonnet, spec review |
| `scripts/plan.py` | Plan validator + wave scheduler (stdlib only) |
| `commands/superlite.md` | `/superlite` entry point |

Run the tests: `python3 -m unittest discover -s tests`

## Honest notes

This is an independent implementation of the workflow described in a public reel about a plugin called Superlite; it is not the original repo. Speed and cost numbers depend on your project; `plan.py` prints a relative cost estimate from the tier mix, not a measured bill.
