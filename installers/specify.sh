#!/usr/bin/env bash
# Spec Kit (specify) do GitHub, instalado como ferramenta do uv.
set -euo pipefail
SCRIPT_DIR="${SCRIPT_DIR:-$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)}"
source "$SCRIPT_DIR/lib/common.sh"
source "$SCRIPT_DIR/lib/verified.sh"

check() { has_cmd specify; }
install() {
  if ! has_cmd uv; then
    echo "uv nao encontrado. Instale primeiro (./setup.sh --only uv)." >&2
    return 1
  fi
  echo "Spec Kit: $SPEC_KIT_VERSION (commit ${SPEC_KIT_COMMIT:0:7})"
  uv tool install specify-cli --from "git+https://github.com/github/spec-kit.git@$SPEC_KIT_COMMIT"
}

case "${1:-}" in
  check) check ;;
  install) install ;;
  *) echo "uso: $0 {check|install}" >&2; exit 2 ;;
esac
