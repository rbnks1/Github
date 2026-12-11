# Game + sound stack (from three Instagram reels, Dec 2026)

Install everything: `bash tools/game-stack/setup.sh` (add `libs` to also clone the engine library sources).
It installs into `~/.local/share/game-stack` and registers everything with Claude Code at user scope. Safe to re-run.

## What's in it

| Reel | Tool | Repo | How Claude uses it |
|---|---|---|---|
| @agi_point | Claude Code Game Studios | [Donchitos/Claude-Code-Game-Studios](https://github.com/Donchitos/Claude-Code-Game-Studios) | 49 agents, 78 skills. Start a game: `git clone ~/.local/share/game-stack/Claude-Code-Game-Studios my-game && cd my-game && claude` |
| @agi_point | Sprite Gen | [aldegad/sprite-gen](https://github.com/aldegad/sprite-gen) | `sprite-gen` CLI + skill: one hero drawing → walk/run/attack atlases. Uses your own Codex/Grok/Claude login or API key |
| @agi_point | Godot MCP | [Coding-Solo/godot-mcp](https://github.com/Coding-Solo/godot-mcp) | MCP server `godot` (14 tools: run project, read errors, edit scenes). Needs Godot 4.4+; set `GODOT_PATH` |
| @agi_point | Godogen | [htdt/godogen](https://github.com/htdt/godogen) | Global skills: Claude builds a whole Godot or three.js game. Paid art needs your own `OPENAI_API_KEY` etc. |
| @agi_point | Unity MCP | [CoplayDev/unity-mcp](https://github.com/CoplayDev/unity-mcp) | MCP server `unityMCP` (48 tools). In Unity: Package Manager > Add from git URL `https://github.com/CoplayDev/unity-mcp.git?path=/MCPForUnity#main` |
| @bruno.ai.made.easy | Earshot | [Leonxlnx/earshot](https://github.com/Leonxlnx/earshot) | `earshot make "a soft success sound" -o s.wav` + MCP server `earshot` (20 tools). CPU only, no keys |
| @bruno.ai.made.easy | sfxwright | [m4bwav/sfxwright](https://github.com/m4bwav/sfxwright) | Claude Code plugin `sfxwright`: shot list → synced sound list, checks timing |
| @bruno.ai.made.easy | Openverse API | [api.openverse.org](https://api.openverse.org/v1/) | Nothing to install. For sound effects ask for `source=freesound&license=cc0` |
| @netsin_ai | Jolt Physics | [jrouwe/JoltPhysics](https://github.com/jrouwe/JoltPhysics) | Built into Godot 4.4+ (Physics > 3D > Physics Engine = Jolt). C++ source in `libs/` |
| @netsin_ai | Recast Navigation | [recastnavigation/recastnavigation](https://github.com/recastnavigation/recastnavigation) | Powers Godot's navigation. C++ source in `libs/` |
| @netsin_ai | Terrain3D | [TokisanGames/Terrain3D](https://github.com/TokisanGames/Terrain3D) | Godot add-on: `bash tools/game-stack/godot-addons.sh <project> terrain3d` |
| @netsin_ai | Voxel Tools | [Zylann/godot_voxel](https://github.com/Zylann/godot_voxel) | Godot add-on: `... godot-addons.sh <project> voxel` |
| @netsin_ai | Effekseer | [effekseer/EffekseerForGodot4](https://github.com/effekseer/EffekseerForGodot4) | Godot add-on: `... godot-addons.sh <project> effekseer` |

Not installed: the **Pozy** plugin (posts videos to your social accounts; no public repo found) and the other 5 of
@netsin_ai's "10 repos" (the caption names only 5; the rest are sent by DM).

## Verified 2026-12-10 (Linux cloud sandbox)

- MCP handshake + tool list: godot-mcp 14 tools, unity-mcp 48 tools (server 10.3.0), earshot 20 tools.
- `earshot make` rendered a 0.36 s success sound; sfxwright synthesized 6 gravel footsteps, sequenced 12 and passed its timing check.
- Game Studios template: 49 agents, 78 skills, session-start and registry hooks run clean.
- `sprite-gen --help` runs; skill linked in `~/.claude/skills/sprite-gen`; godogen skills listed by `npx skills ls -g`.
- Jolt Physics: built, HelloWorld runs, 668/668 unit tests pass.
- Recast: built, 31/31 test cases pass; the rasterization test aborts on a Catch2 "skip" because Recast builds without exceptions (harness quirk).
- Not testable there: Godot/Unity editors (no engine binary in the sandbox), `godot-addons.sh` (GitHub release downloads blocked), Openverse (host blocked). Run those on your own machine.
