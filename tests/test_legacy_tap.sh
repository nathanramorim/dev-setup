#!/usr/bin/env bash
# oh_my_zsh: check falha com o tap legado (para o setup curar) e install remove o tap.
#   bash tests/test_legacy_tap.sh
set -uo pipefail
TESTS_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_DIR="$(cd "$TESTS_DIR/.." && pwd)"
# shellcheck source=tests/test_helpers.sh
source "$TESTS_DIR/test_helpers.sh"

w="$(mktemp -d)"; mkdir -p "$w/bin" "$w/home/.oh-my-zsh"
# brew fake: tudo "instalado"; `tap` lista o tap legado até o untap rodar.
cat > "$w/bin/brew" <<'EOF'
#!/bin/sh
echo "brew $*" >> "$LOG"
case "$1" in
  tap) [ -e "$STATE/untapped" ] || echo romkatv/powerlevel10k ;;
  untap) : > "$STATE/untapped" ;;
  list) exit 0 ;;
esac
exit 0
EOF
chmod +x "$w/bin/brew"
run() { HOME="$w/home" LOG="$w/log" STATE="$w" PATH="$w/bin:/usr/bin:/bin" SCRIPT_DIR="$REPO_DIR" "$REPO_DIR/installers/oh_my_zsh.sh" "$1" >/dev/null 2>&1; echo $?; }

assert_eq "1" "$(run check)" "check falha com o tap legado presente"
run install >/dev/null
assert_contains "$(cat "$w/log")" "brew untap romkatv/powerlevel10k" "install faz o untap"
assert_contains "$(cat "$w/log")" "brew uninstall powerlevel10k" "install desinstala a fórmula do tap antes"
assert_eq "0" "$(run check)" "check passa depois do untap"

# antigravity: reconhece o binário agy em ~/.local/bin mesmo fora do PATH
mkdir -p "$w/home/.local/bin"; : > "$w/home/.local/bin/agy"; chmod +x "$w/home/.local/bin/agy"
HOME="$w/home" PATH="/usr/bin:/bin" SCRIPT_DIR="$REPO_DIR" "$REPO_DIR/installers/antigravity.sh" check; assert_eq "0" "$?" "antigravity check reconhece agy em ~/.local/bin"
rm -rf "$w"
echo "Testes: $TESTS_RUN, falhas: $TESTS_FAILED"
[[ "$TESTS_FAILED" -eq 0 ]]
