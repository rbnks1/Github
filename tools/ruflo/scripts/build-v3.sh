#!/usr/bin/env bash
# Reproducible build of the Ruflo v3 CLI from a fresh checkout.
# Why this exists: the v3 packages depend on each other through pnpm workspace
# links, so building the CLI alone (or with plain `npm install`) fails with
# "Cannot find module '@claude-flow/memory'" and similar. Build in dependency order.
#
# Usage:  scripts/build-v3.sh        (requires node >= 20, pnpm >= 8, a C++ toolchain)
# Result: v3/@claude-flow/cli/bin/cli.js runs;  node v3/@claude-flow/cli/bin/cli.js --version
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
v3="$root/v3"
tsc="$v3/node_modules/.bin/tsc"

command -v pnpm >/dev/null || { echo "pnpm is required (npm i -g pnpm@8)" >&2; exit 1; }

echo "==> Installing workspace dependencies (install scripts off; native module is built below)"
(cd "$v3" && pnpm install --frozen-lockfile --ignore-scripts)

# Dependency order: leaves first, CLI last.
for pkg in shared security memory neural swarm aidefence cli-core mcp cli; do
  echo "==> Building @claude-flow/$pkg"
  (cd "$v3/@claude-flow/$pkg" && pnpm install --frozen-lockfile --ignore-scripts >/dev/null && "$tsc")
done

echo "==> Compiling the better-sqlite3 native module"
(cd "$v3" && pnpm rebuild better-sqlite3)

echo "==> Done:"
node "$v3/@claude-flow/cli/bin/cli.js" --version
