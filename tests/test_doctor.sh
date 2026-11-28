#!/usr/bin/env bash
# Testes do --doctor e da configuração do iTerm2. Rodar com: bash tests/test_doctor.sh
set -uo pipefail
TESTS_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_DIR="$(cd "$TESTS_DIR/.." && pwd)"
# shellcheck source=tests/test_helpers.sh
source "$TESTS_DIR/test_helpers.sh"

run_doctor_in() { # $1 = HOME, $2 = PATH
  HOME="$1" PATH="$2" SCRIPT_DIR="$REPO_DIR" bash -c '
    source "$SCRIPT_DIR/lib/common.sh"; source "$SCRIPT_DIR/lib/registry.sh"; source "$SCRIPT_DIR/lib/doctor.sh"
    run_doctor; echo "EXIT=$?"' 2>&1
}

echo "== doctor: ambiente vazio =="
h="$(mktemp -d)"
out="$(run_doctor_in "$h" "/usr/bin:/bin")"
assert_contains "$out" "[pendente] .zshrc não é o dotfile versionado" "aponta .zshrc pendente"
assert_contains "$out" "correção: ./setup.sh --dotfiles" "sugere correção"
assert_contains "$out" "EXIT=1" "sai com 1 quando há pendências"

echo "== doctor: dotfiles linkados, tap indesejado =="
mkdir -p "$h/bin"
printf '#!/bin/sh\ncase "$1" in tap) echo romkatv/powerlevel10k;; list) exit 0;; esac\n' > "$h/bin/brew"; chmod +x "$h/bin/brew"
ln -s "$REPO_DIR/dotfiles/zshrc" "$h/.zshrc"; ln -s "$REPO_DIR/dotfiles/p10k.zsh" "$h/.p10k.zsh"
ln -s "$REPO_DIR/dotfiles/aliases.zsh" "$h/.aliases.zsh"; ln -s "$REPO_DIR/dotfiles/gitconfig" "$h/.gitconfig"
out="$(run_doctor_in "$h" "$h/bin:/usr/bin:/bin")"
assert_contains "$out" "[ok]       .zshrc aponta" "reconhece .zshrc linkado"
assert_contains "$out" "tap romkatv/powerlevel10k" "avisa do tap de terceiros"
assert_contains "$out" "brew untap romkatv/powerlevel10k" "sugere untap"
rm -rf "$h"

echo "== configure_iterm (dry-run) =="
out="$(DRY_RUN=true bash -c 'source "'"$REPO_DIR"'/lib/dotfiles.sh"; configure_iterm' 2>&1)"
assert_eq "" "$out" "sem iTerm instalado não faz nada"

echo
echo "Testes: $TESTS_RUN, falhas: $TESTS_FAILED"
[[ "$TESTS_FAILED" -eq 0 ]]
