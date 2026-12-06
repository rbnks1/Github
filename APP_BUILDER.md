# Build any app with Claude Code — setup

From the reel "5 Steps To Build ANY App". The workflow lives in the skill [`.claude/skills/app-builder`](.claude/skills/app-builder/SKILL.md) (also copy it to `~/.claude/skills/`).

## One-time setup on your Mac
| Tool | What it is | Install |
|---|---|---|
| Claude Code | The coding agent (use this, not Cowork, to build apps) | `curl -fsSL https://claude.ai/install.sh \| bash`, then run `claude` |
| cmux | Free terminal for running several Claude Code agents side by side | `brew tap manaflow-ai/cmux && brew install --cask cmux` |
| GitHub CLI | Saves your code to GitHub ("file cabinet in the cloud") | `brew install gh && gh auth login` |
| Railway CLI | Hosts your app online with a custom domain ("laptop in the cloud") | `brew install railway && railway login` (account at railway.com) |
| Stripe CLI | Payments, tested locally | `brew install stripe/stripe-cli/stripe && stripe login` (account at stripe.com) |

Optional: link the cmux CLI so agents can send notifications:
`sudo ln -sf "/Applications/cmux.app/Contents/Resources/bin/cmux" /usr/local/bin/cmux`

## About "dangerous mode"
The reel runs Claude Code with `--dangerously-skip-permissions`, so it never asks before acting. That's only safe inside a container or VM. On your own Mac, use auto mode instead (Shift+Tab in Claude Code to switch modes), or allow specific commands in `.claude/settings.json`.

## Using it
In a new empty folder: `claude`, then say "use the app-builder skill: <your app idea>". It writes `PRD.md` first, then builds phase by phase, then walks you through GitHub → Railway → Stripe.

## The planning prompt (to paste into any Claude chat)
```
[INSERT APP IDEA]

Claude, before building:
1. List the core features.
2. Write it up as a PRD with a phased roadmap → a quick win TODAY, then we add complexity and features step by step.

Test as we go: page loads with no errors → buttons/forms work → real APIs work → check security.

How to work with me:
- I'm NOT a coder. Explain everything at a 4th-grade level.
- Tell me what you're doing and why. When you need something, tell me exactly what to do.
- Use a RESTAURANT analogy: food stand → small restaurant → full restaurant with front and back of house.
```
