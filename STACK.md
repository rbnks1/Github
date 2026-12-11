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
`.claude/skills/` holds `claude-stack-picker` plus 3 skills from anthropics/skills that aren't in the global install: `academy-guide`, `discernment-nudge`, `webapp-testing` (Apache 2.0; each carries its own LICENSE.txt, see THIRD_PARTY_NOTICES.md).
The other 16 anthropics/skills (pdf, docx, pptx, xlsx, claude-api, …) were removed to avoid loading duplicate skill descriptions; use the globally installed copies, or the originals in `claude-stack/skills/skills/`.
Skills from the plugin repos were not copied; install those via `/plugin`.

## Tools
- **Scrapling** — web scraper that looks like a real browser, gets past most bot blocking (incl. Cloudflare), and finds data again after a page's layout changes. Repo: https://github.com/D4Vinci/Scrapling. Gives Claude an MCP server (`ScraplingServer`: `make_request`, `browser_fetch_once`, `browser_*` sessions, screenshots).
  Install + connect to Claude Code: `bash tools/scrapling/setup.sh` (needs open internet). Then ask Claude e.g. "scrape the product names from <url>".
- **Kimi backup** — when Claude usage runs out, `claude-kimi` runs Claude Code on Kimi K3 (Moonshot); plain `claude` stays on Claude. `claude-kimi -c` continues the same conversation.
  Install: `bash tools/kimi/install.sh`, then `claude-kimi --check`. Details: `tools/kimi/README.md`.
- **RunPod GPUs** — lets Claude rent GPUs by the hour on RunPod (Blender renders, training, hosting models) through RunPod's official MCP server (147 tools). Repo: https://github.com/runpod/runpod-mcp.
  Install: `bash tools/runpod/setup.sh`, then `/mcp` > runpod > sign in. Stop pods when done: they bill while running. Details: `tools/runpod/README.md`.
- **AI stack (video / design / reverse engineering / voice)** — HyperFrames, Hallmark, REA, VoiceStudio. Install: `bash tools/ai-stack/setup.sh` (auto-runs on session start via `.claude/settings.json`). Routing rules in `CLAUDE.md`.
- **Halo (voice + screen assistant for Mac)** — hold ⌥ Space and ask out loud; Claude sees your screen, searches the web, answers by voice, opens dashboards in a floating panel and points/draws on your screen. Native Swift menu-bar app, macOS 14+.
  Install: `bash tools/halo/scripts/install.sh` (needs Xcode or Command Line Tools), then add your Anthropic API key from the ◎ menu. Details: `tools/halo/README.md`.
- **Game + sound stack** — 13 tools from three Instagram reels: Claude Code Game Studios, Sprite Gen, Godot MCP, Godogen, Unity MCP, Earshot, sfxwright, Openverse, Jolt Physics, Recast, Terrain3D, Voxel Tools, Effekseer.
  Install: `bash tools/game-stack/setup.sh` (add `libs` for engine sources). Godot add-ons: `bash tools/game-stack/godot-addons.sh <project>`. Details + what was verified: `tools/game-stack/README.md`.
