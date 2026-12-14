#!/usr/bin/env bash
# OpenAI Codex CLI via npm.
set -euo pipefail
SCRIPT_DIR="${SCRIPT_DIR:-$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)}"
source "$SCRIPT_DIR/lib/common.sh"
source "$SCRIPT_DIR/lib/versions.sh"

check() {
  load_default_node >/dev/null 2>&1 || true
  has_cmd codex
}
install() { npm_global_install "@openai/codex@$CODEX_VERSION"; }

case "${1:-}" in
  check) check ;;
  install) install ;;
  *) echo "uso: $0 {check|install}" >&2; exit 2 ;;
esac
