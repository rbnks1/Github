# Anthropic's 7 Claude repos (cloned here, shallow)

| # | Repo | What's in it (verified in clone) |
|---|---|---|
| 1 | claude-code | CLI agent: plugins/, examples/, mods/, CHANGELOG |
| 2 | skills | skills/, spec/, template/ |
| 3 | claude-plugins-official | plugins/, external_plugins/ |
| 4 | claude-cookbooks | capabilities, agent SDK, evals, extended_thinking, cost_optimization |
| 5 | claude-quickstarts | customer-support-agent, financial-data-analyst, computer-use-demo, browser-use-demo, agents, managed-agents |
| 6 | prompt-eng-interactive-tutorial | "Anthropic 1P" + AmazonBedrock tracks (last updated 2024) |
| 7 | knowledge-work-plugins | sales, marketing, finance, legal, data, design, engineering, ... |

Shipped from this stack: `.claude/skills/claude-stack-picker` (built from `skills/template`).
Install: `mkdir -p ~/.claude/skills && cp -r .claude/skills/claude-stack-picker ~/.claude/skills/`

## Skills included
`.claude/skills/` holds the 19 skills from anthropics/skills (Apache 2.0; each skill carries its own LICENSE.txt, see THIRD_PARTY_NOTICES.md) plus `claude-stack-picker`.
Skills from the plugin repos were not copied; install those via `/plugin`.
