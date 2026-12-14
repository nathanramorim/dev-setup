#!/usr/bin/env bash
# Plugins do tmux: instala no commit fixado e recusa conteúdo que não confere. Sem rede (git falso).
set -uo pipefail
TESTS_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_DIR="$(cd "$TESTS_DIR/.." && pwd)"
# shellcheck source=tests/test_helpers.sh
source "$TESTS_DIR/test_helpers.sh"

w="$(mktemp -d)"; mkdir -p "$w/bin"
# git falso: "fetch" guarda o commit pedido; "rev-parse" devolve FAKE_SHA, se definido.
cat > "$w/bin/git" <<'FAKE'
#!/bin/sh
dir="$2"; shift 2
case "$1" in
  fetch) for a in "$@"; do sha="$a"; done; echo "$sha" > "$dir/sha" ;;
  rev-parse) if [ -n "$FAKE_SHA" ]; then echo "$FAKE_SHA"; else cat "$dir/sha"; fi ;;
esac
FAKE
chmod +x "$w/bin/git"

run_in() { # $1 = HOME, $2 = comando
  HOME="$1" PATH="$w/bin:/usr/bin:/bin" bash -c 'source "'"$REPO_DIR"'/lib/tmux_plugins.sh"; '"$2" >/dev/null 2>&1
}

run_in "$w/ok" install_tmux_plugins; assert_true $? "instala TPM e plugins"
run_in "$w/ok" tmux_plugins_installed; assert_true $? "reconhece tudo instalado"

echo meu > "$w/ok/.tmux/plugins/tpm/sha"
run_in "$w/ok" install_tmux_plugins
assert_eq meu "$(cat "$w/ok/.tmux/plugins/tpm/sha")" "rodar de novo preserva o que já existe"

FAKE_SHA=outro run_in "$w/ruim" install_tmux_plugins; assert_false $? "commit diferente interrompe"
assert_eq "" "$(ls -A "$w/ruim/.tmux/plugins")" "nada é deixado em ~/.tmux/plugins"

for repo in $(sed -n "s/^set -g @plugin '\([^']*\)'.*/\1/p" "$REPO_DIR/dotfiles/tmux.conf"); do
  grep -q "\"$repo [0-9a-f]\{40\}\"" "$REPO_DIR/lib/tmux_plugins.sh"
  assert_true $? "$repo tem commit fixado"
done

rm -rf "$w"
test_suite_summary
