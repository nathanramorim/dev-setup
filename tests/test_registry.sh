#!/usr/bin/env bash
# Confere o registro: arrays do mesmo tamanho, um installer executável por id,
# contrato check/install respeitado e --list agrupado por categoria.
#   bash tests/test_registry.sh
set -uo pipefail

TESTS_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_DIR="$(cd "$TESTS_DIR/.." && pwd)"
# shellcheck source=tests/test_helpers.sh
source "$TESTS_DIR/test_helpers.sh"
SCRIPT_DIR="$REPO_DIR"
# shellcheck source=lib/registry.sh
source "$REPO_DIR/lib/registry.sh"

echo "== registro =="
assert_eq "${#TOOL_IDS[@]}" "${#TOOL_DESCS[@]}" "TOOL_IDS e TOOL_DESCS têm o mesmo tamanho"
assert_eq "${#TOOL_IDS[@]}" "${#TOOL_CATS[@]}" "TOOL_IDS e TOOL_CATS têm o mesmo tamanho"

assert_eq "${#TOOL_IDS[@]}" "${#TOOL_DEPS[@]}" "TOOL_IDS e TOOL_DEPS têm o mesmo tamanho"
for i in "${!TOOL_IDS[@]}"; do
  for dep in ${TOOL_DEPS[$i]}; do
    known=no; tool_desc "$dep" >/dev/null && known=yes
    assert_eq yes "$known" "dependência $dep de ${TOOL_IDS[$i]} existe no registro"
  done
done

echo
echo "== resolve_with_deps =="
order="$(resolve_with_deps vercel codex specify golangci_lint 2>/dev/null | xargs)"
assert_eq "node vercel codex uv specify go golangci_lint" "$order" "dependências vêm antes e sem repetir"
order="$(resolve_with_deps node vercel 2>/dev/null | xargs)"
assert_eq "node vercel" "$order" "dependência já marcada não duplica"
order="$(resolve_with_deps tmux 2>/dev/null | xargs)"
assert_eq "tmux" "$order" "tmux não puxa nada (roda em qualquer terminal)"
msg="$(resolve_with_deps vercel 2>&1 >/dev/null)"
assert_contains "$msg" "[dependência] node (necessário para vercel)" "avisa a dependência que entrou a mais"

dups="$(printf '%s\n' "${TOOL_IDS[@]}" | sort | uniq -d)"
assert_eq "" "$dups" "nenhum id repetido"

for tool in "${TOOL_IDS[@]}"; do
  script="$REPO_DIR/installers/$tool.sh"
  ok=no; [[ -x "$script" ]] && ok=yes
  assert_eq yes "$ok" "installers/$tool.sh existe e é executável"
  bash -n "$script" 2>/dev/null && ok=yes || ok=no
  assert_eq yes "$ok" "installers/$tool.sh sem erro de sintaxe"
  SCRIPT_DIR="$REPO_DIR" "$script" >/dev/null 2>&1
  assert_eq 2 "$?" "installers/$tool.sh sem argumento sai com 2 (contrato)"
done

out="$(bash "$REPO_DIR/setup.sh" --list)"
for cat in Linguagens Cloud IA Containers Segurança Apps; do
  assert_contains "$out" "$cat" "--list mostra a categoria $cat"
done

echo
echo "== dotfiles (DRY_RUN=true) =="
home_dir="$(mktemp -d)"
printf '[user]\n\temail = teste@exemplo.com\n' > "$home_dir/.gitconfig"
out="$(HOME="$home_dir" SCRIPT_DIR="$REPO_DIR" DRY_RUN=true bash -c 'source "'"$REPO_DIR"'/lib/dotfiles.sh"; apply_dotfiles' 2>&1)"
assert_contains "$out" ".gitconfig.local" "dry-run avisa que criaria o ~/.gitconfig.local"
assert_file_absent "$home_dir/.gitconfig.local" "dry-run não cria o ~/.gitconfig.local"
rm -rf "$home_dir"

home_dir="$(mktemp -d)"
printf '[user]\n\temail = teste@exemplo.com\n' > "$home_dir/.gitconfig"
HOME="$home_dir" SCRIPT_DIR="$REPO_DIR" bash -c 'source "'"$REPO_DIR"'/lib/dotfiles.sh"; apply_dotfiles' >/dev/null 2>&1
email="$(git config --file "$home_dir/.gitconfig.local" user.email 2>/dev/null)"
assert_eq "teste@exemplo.com" "$email" "e-mail do .gitconfig antigo vai para o .gitconfig.local"
name="$(HOME="$home_dir" git config --global user.name 2>/dev/null)"
assert_eq "Nathan Ramos Amorim" "$name" "~/.gitconfig aponta para o gitconfig versionado"
inc="$(HOME="$home_dir" git config --global --includes user.email 2>/dev/null)"
assert_eq "teste@exemplo.com" "$inc" "git enxerga o e-mail pelo include"
rm -rf "$home_dir"

test_suite_summary
exit $?
