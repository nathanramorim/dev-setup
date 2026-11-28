#!/usr/bin/env bash
# FFmpeg completo (audio e video) via Homebrew.
set -euo pipefail
SCRIPT_DIR="${SCRIPT_DIR:-$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)}"
source "$SCRIPT_DIR/lib/common.sh"

check() { has_cmd ffmpeg || brew_formula_installed ffmpeg-full; }
install() { brew_install_formula ffmpeg-full; }

case "${1:-}" in
  check) check ;;
  install) install ;;
  *) echo "uso: $0 {check|install}" >&2; exit 2 ;;
esac
