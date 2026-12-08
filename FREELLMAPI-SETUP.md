# Claude Code plugins + FreeLLMAPI fallback

## Plugins (from the @jack.workflows reel)

Checked with NVIDIA SkillSpector (static scan, no LLM pass) before installing: no real issues found.

```bash
claude plugin marketplace add DietrichGebert/ponytail && claude plugin install ponytail@ponytail
claude plugin marketplace add lemomo-ai/lemo-opuscar && claude plugin install lemo-opuscar@lemolab
claude mcp add --scope user --transport http pozy https://mcp.pozy.ai/mcp   # paid ($29+/mo after 7-day trial); sign in via /mcp
pip install skillspector    # scan a skill before installing: skillspector scan <dir> --no-llm
```

| Plugin | What it does |
|---|---|
| Ponytail | Smaller diffs, fewer tokens, cost/test band (terminal and desktop app only) |
| Lemo-Opuscar | Animated films made in code, in a chosen style |
| SkillSpector | Scans skills/plugins for malicious code |
| Pozy | Posts and answers DMs/comments on your socials, after your yes |
| FreeLLMAPI | Free non-Claude models as a backup (below) |

## FreeLLMAPI: free models when Claude credits run out

`claude` = real Claude. `npx freellmapi launch` = Claude Code on free models, for that session only
(nothing saved to disk). Don't use `setup-claude`: it makes plain `claude` use the free models too.

### One-time setup (about 15 min)

1. `node --version` must be 20.18 or newer (nodejs.org, LTS).
2. Install the desktop app: Microsoft Store "FreeLLMAPI" (Windows) or the `.dmg` from
   https://github.com/tashfeenahmed/freellmapi/releases/latest (Mac). It runs in the tray / menu bar.
3. Tray icon > Open Dashboard > **Keys**: paste free API keys from a few providers:
   Google (aistudio.google.com), Groq (console.groq.com), Cerebras (cloud.cerebras.ai), OpenRouter (openrouter.ai).
   More keys = more free capacity; it moves to the next provider when one hits its limit.
4. Copy the unified key (`freellmapi-...`) from the tray popover.
5. Short command (optional):
   - Mac: `echo 'alias claude-free="FREELLMAPI_URL=http://127.0.0.1:31415 FREELLMAPI_API_KEY=freellmapi-PASTE-YOURS npx freellmapi launch"' >> ~/.zshrc`, then open a new terminal.
   - Windows: `notepad $PROFILE`, add the line below, save, open a new PowerShell:
     `function claude-free { $env:FREELLMAPI_URL="http://127.0.0.1:31415"; $env:FREELLMAPI_API_KEY="freellmapi-PASTE-YOURS"; npx freellmapi launch @args }`

### Day to day

- Have Claude credits: `claude`
- Out of credits: start the FreeLLMAPI app, then `claude-free`
- Credits back: close that session, type `claude`

### Notes

- Switching is manual; nothing detects that credits ran out.
- Free models are weaker than Claude: fine for small tasks, more mistakes on big changes.
- The key in your profile file is a password: never commit or share that file.
- Cloud sessions (claude.ai/code) always run on Claude and can't use this.
- `npx freellmapi list` shows every other app it can connect to (Codex, Cursor, Aider, ...).
- Not tested end to end; written from FreeLLMAPI's own docs.
