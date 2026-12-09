# Claude learning stack

Open these only when a request is about learning or choosing Claude tools:

- `TRAININGS.md` — ordered list of trainings (Claude Academy, prompt engineering tutorial, API course, cookbooks).
- `STACK.md` + `.claude/skills/claude-stack-picker` — which of Anthropic's 7 repos fits a goal.
- `.claude/skills/` — 4 skills not installed globally: `academy-guide`, `claude-stack-picker`, `discernment-nudge`, `webapp-testing`. Other Anthropic skills (pdf, docx, claude-api, …) come from the global install.
- `claude-stack/` — local clones of the 7 repos (git-ignored). If missing, clone before using:
  `for r in claude-code skills claude-plugins-official claude-cookbooks claude-quickstarts prompt-eng-interactive-tutorial knowledge-work-plugins; do git clone -q --depth 1 https://github.com/anthropics/$r claude-stack/$r; done`

# AI tool stack (auto-installed each session by `tools/ai-stack/setup.sh`)

Use these without being asked whenever the request fits:

- **Video** (make/edit/caption a video, product intro, explainer, slideshow, turn photos or a page into MP4) → `/hyperframes` skills (`hyperframes`, `hyperframes-cli`, `media-use`, `slideshow`, `remotion-to-hyperframes`, `reverse-any-video`). CLI: `hyperframes` / `npx hyperframes init|preview|render`. Repo: heygen-com/hyperframes.
- **Website / UI design** (build, redesign, audit a page so it doesn't look AI-generated) → `/hallmark` (build, audit, redesign, study). Repo: nutlope/hallmark.
- **Reverse engineering** (how does this app/binary/website/feature work?) → REA MCP server `rea` (`npx rea-agents`). Only on software the user owns or may analyze. Repo: morluto/rea.
- **Voice** (clone/design a voice, dubbing, TTS, transcription) → VoiceStudio, a local desktop app (needs the user's own machine/GPU; install with `curl -fsSL https://voicestudio.sh/install | sh`). Clone at `~/.local/share/ai-stack/VoiceStudio`. Clone voices only with the owner's permission. Repo: debpalash/VoiceStudio.
