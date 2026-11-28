#!/usr/bin/env bash
# Claude Code CLI pelo instalador nativo oficial (binário em ~/.local/bin, sem Node).
# O pacote npm @anthropic-ai/claude-code deixou de ser o canal recomendado.
set -euo pipefail
SCRIPT_DIR="${SCRIPT_DIR:-$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)}"
source "$SCRIPT_DIR/lib/common.sh"

check() { has_cmd claude || [[ -x "$HOME/.local/bin/claude" ]]; }

install() {
  echo "Aviso: isto vai baixar e executar o instalador oficial de https://claude.ai/install.sh"
  curl -fsSL https://claude.ai/install.sh | bash
  echo "Depois rode: claude (o login é feito por você)."
}

case "${1:-}" in
  check) check ;;
  install) install ;;
  *) echo "uso: $0 {check|install}" >&2; exit 2 ;;
esac
