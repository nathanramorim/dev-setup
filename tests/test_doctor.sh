#!/usr/bin/env bash
# Testes do --doctor e da configuração do iTerm2. Rodar com: bash tests/test_doctor.sh
set -uo pipefail
TESTS_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_DIR="$(cd "$TESTS_DIR/.." && pwd)"
# shellcheck source=tests/test_helpers.sh
source "$TESTS_DIR/test_helpers.sh"
export ITERM_APP=/nao/existe  # não depende do que há na máquina

run_doctor_in() { # $1 = HOME, $2 = PATH
  HOME="$1" PATH="$2" SCRIPT_DIR="$REPO_DIR" bash -c '
    source "$SCRIPT_DIR/lib/common.sh"; source "$SCRIPT_DIR/lib/registry.sh"; source "$SCRIPT_DIR/lib/dotfiles.sh"; source "$SCRIPT_DIR/lib/doctor.sh"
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
mkdir -p "$h/.dev-setup"; cp -R "$REPO_DIR/dotfiles" "$h/.dev-setup/dotfiles"
for pair in zshrc:.zshrc p10k.zsh:.p10k.zsh aliases.zsh:.aliases.zsh gitconfig:.gitconfig tmux.conf:.tmux.conf; do
  ln -s "$h/.dev-setup/dotfiles/${pair%%:*}" "$h/${pair##*:}"
done
out="$(run_doctor_in "$h" "$h/bin:/usr/bin:/bin")"
assert_contains "$out" "[ok]       .zshrc aponta" "reconhece .zshrc linkado"
assert_contains "$out" "tap romkatv/powerlevel10k" "avisa do tap de terceiros"
assert_contains "$out" "./setup.sh --only oh_my_zsh" "sugere reinstalar via setup"
rm -rf "$h"

echo "== configure_iterm (dry-run) =="
out="$(DRY_RUN=true bash -c 'source "'"$REPO_DIR"'/lib/dotfiles.sh"; configure_iterm' 2>&1)"
assert_eq "" "$out" "sem iTerm instalado não faz nada"

echo
echo "Testes: $TESTS_RUN, falhas: $TESTS_FAILED"
[[ "$TESTS_FAILED" -eq 0 ]]
