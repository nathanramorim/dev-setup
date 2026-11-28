#!/usr/bin/env bash
# golangci-lint (linter de Go) via Homebrew.
set -euo pipefail
SCRIPT_DIR="${SCRIPT_DIR:-$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)}"
source "$SCRIPT_DIR/lib/common.sh"

check() { has_cmd golangci-lint || brew_formula_installed golangci-lint; }
install() { brew_install_formula golangci-lint; }

case "${1:-}" in
  check) check ;;
  install) install ;;
  *) echo "uso: $0 {check|install}" >&2; exit 2 ;;
esac
