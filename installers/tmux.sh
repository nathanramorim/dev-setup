#!/usr/bin/env bash
# tmux via Homebrew + TPM (gerenciador de plugins) e plugins do dotfiles/tmux.conf.
set -euo pipefail
SCRIPT_DIR="${SCRIPT_DIR:-$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)}"
source "$SCRIPT_DIR/lib/common.sh"

TPM_DIR="$HOME/.tmux/plugins/tpm"

check() { { has_cmd tmux || brew_formula_installed tmux; } && [[ -d "$TPM_DIR" ]]; }

install() {
  has_cmd tmux || brew_formula_installed tmux || brew_install_formula tmux
  [[ -d "$TPM_DIR" ]] || git clone --depth 1 https://github.com/tmux-plugins/tpm "$TPM_DIR"
  # Os plugins saem do ~/.tmux.conf; sem ele (dotfiles ainda não aplicados) fica para o apply_dotfiles.
  if [[ -f "$HOME/.tmux.conf" ]]; then
    "$TPM_DIR/bin/install_plugins" || true
  fi
}

case "${1:-}" in
  check) check ;;
  install) install ;;
  *) echo "uso: $0 {check|install}" >&2; exit 2 ;;
esac
