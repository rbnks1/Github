# Kimi K3 backup for Claude Code

Run out of Claude usage? Type `claude-kimi` instead of `claude`. You get the same Claude Code app and tools, but the model is **Kimi K3** (Moonshot AI), billed to your Kimi account.
Plain `claude` is never changed, so switching back is just typing `claude` again.

Setup follows Kimi's official guide: https://platform.kimi.ai/docs/guide/claude-code-kimi

## One-time setup (Mac / Linux)
1. Get a Kimi API key and add credit: https://platform.kimi.ai/console/api-keys
2. In a terminal:
   ```bash
   git clone https://github.com/rbnks1/github && cd github/tools/kimi
   bash install.sh        # paste your Kimi key when asked (it is hidden)
   claude-kimi --check    # should print: Kimi OK
   ```
The key is saved in `~/.config/kimi/api_key` (only you can read it). It is never put in this repo.

## Switching

| You want | Type |
|---|---|
| Claude (normal) | `claude` |
| Kimi K3 | `claude-kimi` |
| Carry on the **same conversation** on Kimi after Claude runs out | quit (`/exit`), then `claude-kimi -c` |
| Go back to Claude in that same conversation | quit, then `claude -c` |
| Choose an older conversation to resume | `claude-kimi -r` or `claude -r` |
| Check which one you are on | type `/status` inside Claude Code (Kimi shows `api.moonshot.ai` and `kimi-k3[1m]`) |

Inside one running session you can't switch between Claude and Kimi; quit and start the other command. `-c` brings your conversation with you.

## Options (optional)
- `KIMI_EFFORT=high claude-kimi`: less reasoning. It's cheaper and faster (the default is `max`).
- `MOONSHOT_API_KEY=... claude-kimi`: use a different key for one run.
- `KIMI_MODEL`, `KIMI_BASE_URL`: override the model or endpoint.

## Troubleshooting
- `401`: the key is wrong. Re-create it and put it in `~/.config/kimi/api_key`.
- `429 ... insufficient balance`: the key works, but the Kimi account needs credit.
- `claude-kimi: command not found`: open a new terminal (the installer added `~/.local/bin` to your PATH).
- Don't put Kimi settings into `~/.claude/settings.json`. If you do, plain `claude` will use Kimi as well.
