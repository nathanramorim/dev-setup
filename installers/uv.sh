#!/usr/bin/env bash
# uv (gerenciador de pacotes/ambientes Python) — preferência do usuário sobre pip/venv/conda.
set -euo pipefail
SCRIPT_DIR="${SCRIPT_DIR:-$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)}"
source "$SCRIPT_DIR/lib/common.sh"
source "$SCRIPT_DIR/lib/verified.sh"

check() { has_cmd uv || brew_formula_installed uv; }

install() {
  if has_cmd brew; then
    brew_install_formula uv
  else
    local arch sha tmp
    arch="$(by_arch aarch64 x86_64)"
    sha="$(by_arch "$UV_SHA256_ARM64" "$UV_SHA256_X64")"
    tmp="$(mktemp -d)"
    echo "uv: versão $UV_VERSION"
    download_verified "https://github.com/astral-sh/uv/releases/download/$UV_VERSION/uv-$arch-apple-darwin.tar.gz" \
      256 "$sha" "$tmp/uv.tar.gz"
    tar -xzf "$tmp/uv.tar.gz" -C "$tmp"
    mkdir -p "$HOME/.local/bin"
    cp "$tmp/uv-$arch-apple-darwin/uv" "$tmp/uv-$arch-apple-darwin/uvx" "$HOME/.local/bin/"
    rm -rf "$tmp"
  fi
}

case "${1:-}" in
  check) check ;;
  install) install ;;
  *) echo "uso: $0 {check|install}" >&2; exit 2 ;;
esac
