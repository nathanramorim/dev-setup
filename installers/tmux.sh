#!/usr/bin/env bash
# tmux via Homebrew + TPM e os plugins do dotfiles/tmux.conf (commits fixos).
set -euo pipefail
SCRIPT_DIR="${SCRIPT_DIR:-$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)}"
source "$SCRIPT_DIR/lib/common.sh"
source "$SCRIPT_DIR/lib/tmux_plugins.sh"

has_tmux() { has_cmd tmux || brew_formula_installed tmux; }

check() { has_tmux && tmux_plugins_installed; }

install() {
  has_tmux || brew_install_formula tmux
  install_tmux_plugins
}

case "${1:-}" in
  check) check ;;
  install) install ;;
  *) echo "uso: $0 {check|install}" >&2; exit 2 ;;
esac
