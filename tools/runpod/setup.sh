#!/bin/bash
# Gives Claude Code rented GPUs on RunPod (https://github.com/runpod/runpod-mcp).
# Default: installs the official RunPod plugin (skills + hosted MCP server, sign-in by OAuth).
#   bash tools/runpod/setup.sh            # plugin; then run /mcp in Claude Code and sign in to RunPod
#   RUNPOD_API_KEY=... bash tools/runpod/setup.sh --key    # hosted server with an API key (no browser, e.g. CI)
#   RUNPOD_API_KEY=... bash tools/runpod/setup.sh --local  # build the server from source, run it locally
# Safe to run more than once.
set -e
case "$1" in
  --key)
    : "${RUNPOD_API_KEY:?set RUNPOD_API_KEY first (runpod.io > Settings > API Keys)}"
    claude mcp get runpod >/dev/null 2>&1 || claude mcp add --transport http runpod -s user \
      https://mcp.runpod.io/ --header "Authorization: Bearer $RUNPOD_API_KEY" ;;
  --local)
    : "${RUNPOD_API_KEY:?set RUNPOD_API_KEY first (runpod.io > Settings > API Keys)}"
    dir="${RUNPOD_MCP_DIR:-$HOME/.local/share/runpod-mcp}"
    [ -d "$dir/.git" ] || git clone -q --depth 1 https://github.com/runpod/runpod-mcp.git "$dir"
    (cd "$dir" && git pull -q --ff-only && npx -y pnpm@10 install --frozen-lockfile >/dev/null && npx -y pnpm@10 build >/dev/null)
    claude mcp get runpod >/dev/null 2>&1 || claude mcp add -s user runpod \
      -e RUNPOD_API_KEY="$RUNPOD_API_KEY" -- node "$dir/dist/stdio.mjs" ;;
  *)
    claude plugin marketplace add runpod/runpod-plugins-official
    claude plugin install runpod@runpod
    echo "Done. In Claude Code run /mcp, pick 'runpod' and sign in to RunPod." ;;
esac
