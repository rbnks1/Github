#!/usr/bin/env bash
# Installs claude-kimi to ~/.local/bin and saves your Kimi key (private, mode 600).
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
bin="$HOME/.local/bin"; keydir="$HOME/.config/kimi"
mkdir -p "$bin" "$keydir"
install -m 755 "$here/claude-kimi" "$bin/claude-kimi"
if [ ! -s "$keydir/api_key" ]; then
  printf "Paste your Kimi API key (from https://platform.kimi.ai/console/api-keys): "
  read -rs key; echo
  umask 077; printf '%s\n' "$key" > "$keydir/api_key"
fi
chmod 600 "$keydir/api_key"
case ":$PATH:" in *":$bin:"*) ;; *)
  rc="$HOME/.bashrc"; [ -n "${ZSH_VERSION:-}" ] || [ "$(basename "${SHELL:-}")" = zsh ] && rc="$HOME/.zshrc"
  echo 'export PATH="$HOME/.local/bin:$PATH"' >> "$rc"
  echo "Added ~/.local/bin to PATH in $rc. Open a new terminal (or: source $rc)." ;;
esac
echo "Installed. Test it:  claude-kimi --check"
