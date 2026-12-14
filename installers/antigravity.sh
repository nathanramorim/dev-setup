#!/usr/bin/env bash
# Antigravity CLI — pacote oficial com versão e checksum fixos.
set -euo pipefail
SCRIPT_DIR="${SCRIPT_DIR:-$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)}"
source "$SCRIPT_DIR/lib/common.sh"
source "$SCRIPT_DIR/lib/verified.sh"

check() { has_cmd agy || has_cmd antigravity || [[ -x "$HOME/.local/bin/agy" ]]; }

install() {
  local dir file sha tmp
  dir="$(by_arch darwin-arm darwin-x64)"
  file="$(by_arch cli_mac_arm64 cli_mac_x64)"
  sha="$(by_arch "$ANTIGRAVITY_SHA512_ARM64" "$ANTIGRAVITY_SHA512_X64")"
  tmp="$(mktemp -d)"
  echo "Antigravity CLI: versão $ANTIGRAVITY_VERSION"
  download_verified "https://storage.googleapis.com/antigravity-public/antigravity-cli/$ANTIGRAVITY_VERSION-$ANTIGRAVITY_BUILD/$dir/$file.tar.gz" \
    512 "$sha" "$tmp/agy.tar.gz"
  tar -xzf "$tmp/agy.tar.gz" -C "$tmp" antigravity
  mkdir -p "$HOME/.local/bin"
  cp "$tmp/antigravity" "$HOME/.local/bin/agy"
  chmod +x "$HOME/.local/bin/agy"
  rm -rf "$tmp"
  # Configuração de shell, como no instalador oficial (falha aqui não é fatal).
  "$HOME/.local/bin/agy" install || true
}

case "${1:-}" in
  check) check ;;
  install) install ;;
  *) echo "uso: $0 {check|install}" >&2; exit 2 ;;
esac
