#!/usr/bin/env bash
# Forge SDD (CLI da metodologia) via npm.
set -euo pipefail
SCRIPT_DIR="${SCRIPT_DIR:-$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)}"
source "$SCRIPT_DIR/lib/common.sh"
source "$SCRIPT_DIR/lib/versions.sh"

check() {
  load_default_node >/dev/null 2>&1 || true
  has_cmd forge-sdd
}
install() { npm_global_install "@nathanramorim/forge-sdd@$FORGE_SDD_VERSION"; }

case "${1:-}" in
  check) check ;;
  install) install ;;
  *) echo "uso: $0 {check|install}" >&2; exit 2 ;;
esac
