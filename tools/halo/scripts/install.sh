#!/bin/zsh
# Builds Halo, copies it to ~/Applications, and launches it.
set -euo pipefail
cd "$(dirname "$0")/.."
./scripts/build-app.sh
mkdir -p "$HOME/Applications"
pkill -x Halo 2>/dev/null || true
rm -rf "$HOME/Applications/Halo.app"
cp -R build/Halo.app "$HOME/Applications/Halo.app"
open "$HOME/Applications/Halo.app"
echo "Installed to ~/Applications/Halo.app and launched. Look for the ◎ icon in the menu bar."
