#!/usr/bin/env bash
# Testes de ensure_homebrew (instalação real, com curl/sudo fakes). Rodar com:
#   bash tests/test_homebrew_install.sh

set -uo pipefail

TESTS_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_DIR="$(cd "$TESTS_DIR/.." && pwd)"
# shellcheck source=tests/test_helpers.sh
source "$TESTS_DIR/test_helpers.sh"

# $1 = tty (true|false), $2 = sudo -n ok (true|false). Saída: "exit|log".
run_case() {
  local tty="$1" sudo_ok="$2" w
  w="$(mktemp -d)"; mkdir -p "$w/bin"
  printf 'echo "INSTALADOR NONINT=[${NONINTERACTIVE:-}]"\n' > "$w/install.sh"
  # curl falso: "baixa" o instalador de mentira para o destino pedido (-fsSL -o destino url).
  printf '#!/bin/sh\ncp "%s/install.sh" "$3"\n' "$w" > "$w/bin/curl"
  if [[ "$sudo_ok" == "true" ]]; then
    printf '#!/bin/sh\necho "sudo $*" >> "$LOG"\nexit 0\n' > "$w/bin/sudo"
  else
    printf '#!/bin/sh\necho "sudo $*" >> "$LOG"\nexit 1\n' > "$w/bin/sudo"
  fi
  chmod +x "$w/bin/curl" "$w/bin/sudo"
  local out code
  out="$(LOG="$w/log" PATH="$w/bin:/usr/bin:/bin" DRY_RUN=false bash -c '
    source "'"$REPO_DIR"'/lib/detect_os.sh"
    [[ "'"${3:-}"'" == "adulterado" ]] || HOMEBREW_INSTALL_SHA256="$(shasum -a 256 "'"$w"'/install.sh" | cut -d" " -f1)"
    brew_prefix() { echo "'"$w"'/brewroot"; }
    mkdir -p "$(brew_prefix)/bin"
    printf "#!/bin/sh\necho true\n" > "$(brew_prefix)/bin/brew"; chmod +x "$(brew_prefix)/bin/brew"
    _has_tty() { '"$tty"'; }
    ensure_homebrew' 2>&1)"
  code=$?
  echo "$code|$out|$(cat "$w/log" 2>/dev/null)"
  rm -rf "$w"
}

echo "== ensure_homebrew (instalação) =="

r="$(run_case true true)"
assert_contains "$r" "sudo -v" "TTY: chama sudo -v"
assert_contains "$r" "NONINT=[]" "TTY: instala SEM NONINTERACTIVE"

r="$(run_case true false)"
assert_eq "1" "${r%%|*}" "TTY: sudo -v falha => exit 1"

r="$(run_case false false)"
assert_eq "1" "${r%%|*}" "sem TTY e sem sudo sem senha => exit 1"
assert_contains "$r" "sem sudo sem senha" "sem TTY: mensagem acionável"

r="$(run_case false true)"
assert_contains "$r" "NONINT=[1]" "sem TTY com sudo -n ok: usa NONINTERACTIVE=1"

r="$(run_case false true adulterado)"
assert_eq "1" "${r%%|*}" "checksum diferente => exit 1"
assert_contains "$r" "não confere" "checksum diferente: avisa"
[[ "$r" != *"INSTALADOR"* ]]; assert_true $? "checksum diferente: nada é executado"

echo
echo "Testes: $TESTS_RUN, falhas: $TESTS_FAILED"
[[ "$TESTS_FAILED" -eq 0 ]]
