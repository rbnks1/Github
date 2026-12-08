#!/bin/bash
# Installs Scrapling (https://github.com/D4Vinci/Scrapling) and registers its MCP server with Claude Code.
# Needs open internet access. Safe to run more than once.
pip install -q "scrapling[ai]" || exit 1
scrapling install >/dev/null 2>&1 || echo "scrapling: browser install failed (HTTP fetching still works)"
claude mcp get ScraplingServer >/dev/null 2>&1 || claude mcp add -s user ScraplingServer -- "$(command -v scrapling)" mcp
