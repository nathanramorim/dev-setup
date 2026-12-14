#!/usr/bin/env bash
# pnpm pelo binário da release oficial, com versão e checksum fixos.
set -euo pipefail
SCRIPT_DIR="${SCRIPT_DIR:-$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)}"
source "$SCRIPT_DIR/lib/common.sh"
source "$SCRIPT_DIR/lib/verified.sh"

check() { has_cmd pnpm; }
install() {
  local arch sha tmp
  arch="$(by_arch arm64 x64)"
  sha="$(by_arch "$PNPM_SHA256_ARM64" "$PNPM_SHA256_X64")"
  tmp="$(mktemp -d)"
  echo "pnpm: versão $PNPM_VERSION_PIN"
  download_verified "https://github.com/pnpm/pnpm/releases/download/v$PNPM_VERSION_PIN/pnpm-darwin-$arch.tar.gz" \
    256 "$sha" "$tmp/pnpm.tar.gz"
  tar -xzf "$tmp/pnpm.tar.gz" -C "$tmp"
  # Mesmo passo do instalador oficial: o próprio pnpm se copia para PNPM_HOME e ajusta o PATH.
  # Roda de dentro da pasta temporária para não pegar scripts "setup" de um projeto local.
  (cd "$tmp" && ./pnpm pm setup --force)
  rm -rf "$tmp"
}

case "${1:-}" in
  check) check ;;
  install) install ;;
  *) echo "uso: $0 {check|install}" >&2; exit 2 ;;
esac
