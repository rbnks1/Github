#!/bin/bash
# Game + sound stack from three Instagram reels (Dec 2026). Safe to run more than once.
# Installs into ~/.local/share/game-stack and registers MCP servers / plugins / skills with Claude Code (user scope).
# Needs: git, python3 (3.10+), uv, node/npx, claude. Optional: Godot 4.4+ (GODOT_PATH), Unity 2021.3+, ffmpeg, cmake.
# Usage: bash tools/game-stack/setup.sh            # everything
#        bash tools/game-stack/setup.sh libs       # also clone Jolt / Recast / Terrain3D / Voxel Tools / Effekseer sources
set -u
GS="${GAME_STACK_DIR:-$HOME/.local/share/game-stack}"
BIN="$HOME/.local/bin"
mkdir -p "$GS" "$BIN" "$HOME/.claude/skills"
ok()   { echo "  ok    $*"; }
fail() { echo "  FAIL  $*"; FAILED=1; }
FAILED=0

clone() { # clone <owner/repo> <dir>: shallow clone, or fast-forward if present
  if [ -d "$2/.git" ]; then git -C "$2" pull -q --ff-only 2>/dev/null || true
  else GIT_LFS_SKIP_SMUDGE=1 git clone -q --depth 1 "https://github.com/$1" "$2"; fi
}
mcp_add() { # mcp_add <name> <cmd...>: register once at user scope
  local n="$1"; shift
  claude mcp get "$n" >/dev/null 2>&1 || claude mcp add -s user "$n" -- "$@" >/dev/null
}

echo "== Reel 2: Claude game plugins"
# 1. Claude Code Game Studios (Donchitos) - 49-agent studio template. Use it by cloning it as your game folder.
clone Donchitos/Claude-Code-Game-Studios "$GS/Claude-Code-Game-Studios" && ok "Claude Code Game Studios template -> $GS/Claude-Code-Game-Studios" || fail "Claude Code Game Studios"

# 2. Sprite Gen (aldegad) - sprite sheets + animation atlases. CLI in its own venv + Claude skill.
clone aldegad/sprite-gen "$GS/sprite-gen" \
  && { [ -x "$GS/venvs/sprite-gen/bin/sprite-gen" ] || { python3 -m venv "$GS/venvs/sprite-gen" && "$GS/venvs/sprite-gen/bin/pip" install -q -e "$GS/sprite-gen"; }; } \
  && ln -sfn "$GS/venvs/sprite-gen/bin/sprite-gen" "$BIN/sprite-gen" \
  && ln -sfn "$GS/sprite-gen" "$HOME/.claude/skills/sprite-gen" \
  && ok "sprite-gen CLI + skill" || fail "sprite-gen"

# 3. Godot MCP (Coding-Solo) - launch/run/debug Godot from Claude. Needs Godot on this machine to do anything.
if [ -n "${GODOT_PATH:-}" ] || command -v godot >/dev/null 2>&1; then
  GP="${GODOT_PATH:-$(command -v godot)}"
  claude mcp get godot >/dev/null 2>&1 || claude mcp add -s user godot -e GODOT_PATH="$GP" -- npx -y @coding-solo/godot-mcp >/dev/null
else
  mcp_add godot npx -y @coding-solo/godot-mcp
  echo "        (no Godot found: install Godot 4.4+ and re-run with GODOT_PATH=/path/to/godot)"
fi
claude mcp get godot >/dev/null 2>&1 && ok "godot MCP server" || fail "godot MCP"

# 4. Godogen (htdt) - skills that build whole games in Godot or three.js.
npx -y skills add htdt/godogen -g -y -a claude-code >/dev/null 2>&1 && ok "godogen skills" || fail "godogen skills"

# 5. Unity MCP (CoplayDev) - server here; the Unity package goes in your Unity project (see README).
uv tool install -q mcpforunityserver >/dev/null 2>&1 || uv tool upgrade -q mcpforunityserver >/dev/null 2>&1
mcp_add unityMCP mcp-for-unity --transport stdio
command -v mcp-for-unity >/dev/null && ok "Unity MCP server (add the Unity package in Unity to connect)" || fail "Unity MCP server"

echo "== Reel 3: sound for Claude"
# 6. Earshot (Leonxlnx) - 900+ sound designs as code, CLI + MCP server.
command -v earshot >/dev/null || uv tool install -q "earshot[mcp] @ git+https://github.com/Leonxlnx/earshot" >/dev/null 2>&1
mcp_add earshot earshot mcp
command -v earshot >/dev/null && ok "earshot CLI + MCP" || fail "earshot"

# 7. sfxwright (m4bwav) - shot list -> synced sound list, Claude Code plugin.
claude plugin marketplace list 2>/dev/null | grep -q sfxwright || claude plugin marketplace add m4bwav/sfxwright >/dev/null 2>&1
claude plugin list 2>/dev/null | grep -q 'sfxwright@sfxwright' || claude plugin install sfxwright@sfxwright >/dev/null 2>&1
claude plugin list 2>/dev/null | grep -q 'sfxwright@sfxwright' && ok "sfxwright plugin" || fail "sfxwright plugin"
# 8. Openverse API needs no install: https://api.openverse.org/v1/audio/?q=whoosh&source=freesound&license=cc0

echo "== Reel 1: engine libraries"
if [ "${1:-}" = "libs" ]; then
  for r in jrouwe/JoltPhysics recastnavigation/recastnavigation TokisanGames/Terrain3D Zylann/godot_voxel effekseer/EffekseerForGodot4; do
    clone "$r" "$GS/libs/${r#*/}" && ok "$r source -> $GS/libs/${r#*/}" || fail "$r"
  done
else
  echo "  skip  sources (run with 'libs'). For a Godot project use: bash tools/game-stack/godot-addons.sh <project>"
fi

[ "$FAILED" = 0 ] && echo "game-stack: all installed" || { echo "game-stack: some steps failed (see FAIL lines)"; exit 1; }
