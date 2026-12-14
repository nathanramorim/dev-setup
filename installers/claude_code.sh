#!/usr/bin/env bash
# Claude Code CLI nativo (binário em ~/.local/bin, sem Node), com versão e checksum fixos.
# O pacote npm @anthropic-ai/claude-code deixou de ser o canal recomendado.
set -euo pipefail
SCRIPT_DIR="${SCRIPT_DIR:-$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)}"
source "$SCRIPT_DIR/lib/common.sh"
source "$SCRIPT_DIR/lib/verified.sh"

check() { has_cmd claude || [[ -x "$HOME/.local/bin/claude" ]]; }

install() {
  local platform sha tmp
  platform="darwin-$(by_arch arm64 x64)"
  sha="$(by_arch "$CLAUDE_CODE_SHA256_ARM64" "$CLAUDE_CODE_SHA256_X64")"
  tmp="$(mktemp -d)"
  echo "Claude Code: versão $CLAUDE_CODE_VERSION"
  download_verified "https://downloads.claude.ai/claude-code-releases/$CLAUDE_CODE_VERSION/$platform/claude" \
    256 "$sha" "$tmp/claude"
  chmod +x "$tmp/claude"
  (cd "$tmp" && ./claude install "$CLAUDE_CODE_VERSION")
  rm -rf "$tmp"
  echo "Depois rode: claude (o login é feito por você)."
}

case "${1:-}" in
  check) check ;;
  install) install ;;
  *) echo "uso: $0 {check|install}" >&2; exit 2 ;;
esac
