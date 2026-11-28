#!/usr/bin/env bash
# gitleaks: procura segredos em repos (rodar sob demanda, veja o alias scan-segredos).
set -euo pipefail
SCRIPT_DIR="${SCRIPT_DIR:-$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)}"
source "$SCRIPT_DIR/lib/common.sh"

check() { has_cmd gitleaks || brew_formula_installed gitleaks; }
install() { brew_install_formula gitleaks; }

case "${1:-}" in
  check) check ;;
  install) install ;;
  *) echo "uso: $0 {check|install}" >&2; exit 2 ;;
esac
