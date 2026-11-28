#!/usr/bin/env bash
# Menu em abas: navegação, marcação persistente e itens instalados travados (via PTY).
#   bash tests/test_menu_tabs.sh
set -uo pipefail
TESTS_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_DIR="$(cd "$TESTS_DIR/.." && pwd)"
# shellcheck source=tests/test_helpers.sh
source "$TESTS_DIR/test_helpers.sh"
SCRIPT_DIR="$REPO_DIR"
source "$REPO_DIR/lib/registry.sh"
source "$REPO_DIR/lib/menu.sh"

echo "== menu em abas =="
cats="$(_menu_cats | xargs)"
assert_eq "Linguagens Terminal Cloud IA Containers Utilitários Segurança Apps" "$cats" "8 abas na ordem do registro"
assert_eq " 0 1 2 3 4 5" "$(_menu_tab_items Linguagens)" "itens da aba Linguagens"

if ! command -v python3 >/dev/null; then echo "  (python3 ausente: testes de PTY pulados)"; exit 0; fi
run() { python3 -I "$TESTS_DIR/test_menu_tabs.py" "$REPO_DIR" "$@"; }

assert_eq "node" "$(run ' \n')" "espaço marca o primeiro item e enter confirma"
assert_eq "node oh_my_zsh" "$(run ' \x1b[C \n')" "marca em uma aba, troca para a próxima e marca o primeiro de lá"
assert_eq "node" "$(run ' \x1b[C\x1b[D\n')" "marcação persiste ao ir e voltar de aba"
assert_eq "pnpm" "$(run '\x1b[B \n')" "seta para baixo move o cursor"
assert_eq "oh_my_zsh" "$(run '\t \n')" "Tab troca de aba"
assert_eq "" "$(run ' \n' ' node ')" "item instalado não pode ser marcado"

echo
echo "Testes: $TESTS_RUN, falhas: $TESTS_FAILED"
[[ "$TESTS_FAILED" -eq 0 ]]
