#!/usr/bin/env bash
# bootstrap_path: coloca brew, ~/.local/bin e pnpm no PATH sem depender do shell rc.
#   bash tests/test_bootstrap_path.sh
set -uo pipefail
TESTS_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_DIR="$(cd "$TESTS_DIR/.." && pwd)"
# shellcheck source=tests/test_helpers.sh
source "$TESTS_DIR/test_helpers.sh"

w="$(mktemp -d)"
mkdir -p "$w/home/.local/bin" "$w/home/Library/pnpm/bin" "$w/brewroot/bin"
printf '#!/bin/sh\necho "export PATH=\\"%s/brewroot/bin:\\$PATH\\""\n' "$w" > "$w/brewroot/bin/brew"; chmod +x "$w/brewroot/bin/brew"
unset PNPM_HOME
out="$(HOME="$w/home" PATH="/usr/bin:/bin" bash -c '
  source "'"$REPO_DIR"'/lib/detect_os.sh"
  brew_prefix() { echo "'"$w"'/brewroot"; }
  bootstrap_path
  echo "$PATH"')"
assert_contains "$out" "$w/home/.local/bin" "~/.local/bin entra no PATH"
assert_contains "$out" "$w/home/Library/pnpm/bin" "pnpm/bin entra no PATH"
assert_contains "$out" "$w/brewroot/bin" "brew entra no PATH mesmo sem shell rc"
rm -rf "$w"
echo "Testes: $TESTS_RUN, falhas: $TESTS_FAILED"
[[ "$TESTS_FAILED" -eq 0 ]]
