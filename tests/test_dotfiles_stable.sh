#!/usr/bin/env bash
# Dotfiles são copiados para ~/.dev-setup e os links sobrevivem à remoção da pasta de origem.
set -uo pipefail
TESTS_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_DIR="$(cd "$TESTS_DIR/.." && pwd)"
# shellcheck source=tests/test_helpers.sh
source "$TESTS_DIR/test_helpers.sh"
export ITERM_APP=/nao/existe  # não mexe no iTerm de quem roda o teste

w="$(mktemp -d)"; mkdir -p "$w/home" "$w/src"
cp -R "$REPO_DIR/dotfiles" "$w/src/dotfiles"
HOME="$w/home" SCRIPT_DIR="$w/src" PATH="/usr/bin:/bin" bash -c '
  source "'"$REPO_DIR"'/lib/dotfiles.sh"; apply_dotfiles' >/dev/null 2>&1
rm -rf "$w/src"   # simula apagar a pasta de Downloads
[[ -r "$w/home/.zshrc" ]] && r=ok || r=quebrado
assert_eq ok "$r" ".zshrc continua legível depois de apagar a pasta de origem"
assert_eq "$w/home/.dev-setup/dotfiles/zshrc" "$(readlink "$w/home/.zshrc")" "link aponta para ~/.dev-setup"
rm -rf "$w"
echo "Testes: $TESTS_RUN, falhas: $TESTS_FAILED"
[[ "$TESTS_FAILED" -eq 0 ]]
