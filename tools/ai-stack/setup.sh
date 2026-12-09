#!/bin/bash
# Installs the 4 repos from the "four free repos" reel and wires them into Claude Code.
# Idempotent; safe to run every session. Needs open internet (github.com, npm).
#   HyperFrames  heygen-com/hyperframes  - video from HTML/prompts (skills + `hyperframes` CLI)
#   Hallmark     nutlope/hallmark        - anti-AI-slop design skill
#   REA          morluto/rea             - reverse-engineering MCP server (rea-agents)
#   VoiceStudio  debpalash/VoiceStudio   - local voice cloning app (desktop; cloned for reference)
set -u
SRC="${AI_STACK_DIR:-$HOME/.local/share/ai-stack}"
SK="$HOME/.claude/skills"
mkdir -p "$SRC" "$SK"

fetch() { # owner/repo
  local d="$SRC/${1#*/}"
  if [ -d "$d/.git" ]; then git -C "$d" pull -q --ff-only 2>/dev/null || true
  else GIT_LFS_SKIP_SMUDGE=1 git clone -q --depth 1 "https://github.com/$1.git" "$d" 2>/dev/null || echo "ai-stack: clone failed: $1"; fi
}
copy_skills() { # dir-containing-skill-folders
  for s in "$1"/*/; do [ -f "$s/SKILL.md" ] && { rm -rf "$SK/$(basename "$s")"; cp -r "$s" "$SK/$(basename "$s")"; }; done
}

fetch nutlope/hallmark;       [ -d "$SRC/hallmark/skills" ]   && copy_skills "$SRC/hallmark/skills"
fetch heygen-com/hyperframes; [ -d "$SRC/hyperframes/skills" ] && copy_skills "$SRC/hyperframes/skills"
fetch debpalash/VoiceStudio

command -v hyperframes >/dev/null 2>&1 || npm i -g hyperframes >/dev/null 2>&1 || echo "ai-stack: hyperframes CLI install failed (use npx hyperframes)"
if command -v claude >/dev/null 2>&1; then
  claude mcp get rea >/dev/null 2>&1 || claude mcp add -s user rea -- npx -y rea-agents mcp >/dev/null 2>&1 || echo "ai-stack: REA MCP registration failed"
fi
echo "ai-stack: ready (skills in $SK)"
