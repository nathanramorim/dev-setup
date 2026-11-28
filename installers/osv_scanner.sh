#!/usr/bin/env bash
# osv-scanner: procura dependencias vulneraveis (rodar sob demanda, veja o alias scan-vulns).
set -euo pipefail
SCRIPT_DIR="${SCRIPT_DIR:-$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)}"
source "$SCRIPT_DIR/lib/common.sh"

check() { has_cmd osv-scanner || brew_formula_installed osv-scanner; }
install() { brew_install_formula osv-scanner; }

case "${1:-}" in
  check) check ;;
  install) install ;;
  *) echo "uso: $0 {check|install}" >&2; exit 2 ;;
esac
