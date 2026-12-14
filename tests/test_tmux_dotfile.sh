#!/usr/bin/env bash
# apply_dotfiles liga o ~/.tmux.conf e o tmux.conf versionado carrega sem erro.
set -uo pipefail
TESTS_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_DIR="$(cd "$TESTS_DIR/.." && pwd)"
# shellcheck source=tests/test_helpers.sh
source "$TESTS_DIR/test_helpers.sh"
export ITERM_APP=/nao/existe  # não mexe no iTerm de quem roda o teste

w="$(mktemp -d)"; mkdir -p "$w/home"
HOME="$w/home" SCRIPT_DIR="$REPO_DIR" PATH="/usr/bin:/bin" bash -c '
  source "'"$REPO_DIR"'/lib/dotfiles.sh"; apply_dotfiles' >/dev/null 2>&1
assert_eq "$w/home/.dev-setup/dotfiles/tmux.conf" "$(readlink "$w/home/.tmux.conf")" "~/.tmux.conf aponta para ~/.dev-setup"

if command -v tmux >/dev/null 2>&1; then
  sock="dev-setup-test-$$"
  # HOME temporário: o teste não carrega os plugins nem restaura sessões de quem roda.
  export HOME="$w/home" TMUX_TMPDIR="$w"; unset TMUX
  tmux -L "$sock" -f "$REPO_DIR/dotfiles/tmux.conf" new-session -d -s t >/dev/null 2>&1 && r=ok || r=erro
  assert_eq ok "$r" "tmux.conf carrega sem erro"
  assert_eq "escape-time 0" "$(tmux -L "$sock" show -sg escape-time 2>/dev/null)" "Esc sem atraso"
  assert_eq "extended-keys on" "$(tmux -L "$sock" show -s extended-keys 2>/dev/null)" "Shift+Enter chega ao Claude"
  keys="$(tmux -L "$sock" list-keys -T root 2>/dev/null | grep -cE '^bind-key +-T root +C-[jkl] ' || true)"
  assert_eq 0 "$keys" "Ctrl+j, Ctrl+k e Ctrl+l chegam ao Claude"
  tmux -L "$sock" kill-server >/dev/null 2>&1
fi
rm -rf "$w"
echo "Testes: $TESTS_RUN, falhas: $TESTS_FAILED"
[[ "$TESTS_FAILED" -eq 0 ]]
