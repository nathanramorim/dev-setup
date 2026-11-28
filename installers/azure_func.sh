#!/usr/bin/env bash
# Azure Functions Core Tools v4 (func) via tap oficial da Microsoft.
set -euo pipefail
SCRIPT_DIR="${SCRIPT_DIR:-$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)}"
source "$SCRIPT_DIR/lib/common.sh"

check() { has_cmd func || brew_formula_installed azure-functions-core-tools@4; }
install() {
  brew tap azure/functions
  brew_install_formula azure-functions-core-tools@4
}

case "${1:-}" in
  check) check ;;
  install) install ;;
  *) echo "uso: $0 {check|install}" >&2; exit 2 ;;
esac
