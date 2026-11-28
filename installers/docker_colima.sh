#!/usr/bin/env bash
# Docker CLI + Colima (runtime de containers leve, sem interface).
set -euo pipefail
SCRIPT_DIR="${SCRIPT_DIR:-$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)}"
source "$SCRIPT_DIR/lib/common.sh"

check() { has_cmd docker && has_cmd colima; }
install() {
  brew_formula_installed docker || brew_install_formula docker
  brew_formula_installed colima || brew_install_formula colima
  echo "Para subir o runtime: colima start"
}

case "${1:-}" in
  check) check ;;
  install) install ;;
  *) echo "uso: $0 {check|install}" >&2; exit 2 ;;
esac
