---
name: claude-stack-picker
description: Use when starting a new Claude project and deciding which official Anthropic repo to start from (claude-code, skills, claude-plugins-official, claude-cookbooks, claude-quickstarts, prompt-eng-interactive-tutorial, knowledge-work-plugins). Maps a goal to the right repo and the first directory to open.
---

# Claude stack picker

Map the user's goal to a starting point. Repos are cloned under `claude-stack/` at the root of the rbnks1/Github repo (clone from `https://github.com/anthropics/<repo>` if missing).

| Goal | Start here |
|---|---|
| Terminal coding agent, hooks, plugins for Claude Code | `claude-code/` (see `plugins/`, `examples/`) |
| Teach Claude a reusable skill (docs, PDFs, slides, sheets) | `skills/template/SKILL.md`, examples in `skills/skills/` |
| Install a ready-made plugin (review, commit, security) | `claude-plugins-official/plugins/` |
| Learn a technique with runnable notebooks (tool use, agents, thinking, cost) | `claude-cookbooks/` |
| Deployable starter app (support agent, data analyst, computer use) | `claude-quickstarts/` |
| Learn prompting from scratch | `prompt-eng-interactive-tutorial/` |
| Role-based plugins (sales, marketing, finance, legal, data) | `knowledge-work-plugins/` |

Steps: 1) ask the goal if unclear, 2) pick one row, 3) open its README, 4) propose the first concrete command or file to edit. Recommend one repo, not several.
