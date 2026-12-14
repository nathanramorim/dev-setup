#!/usr/bin/env bash
# Testes para installers/node.sh e installers/claude_code.sh usando um nvm.sh
# "stub" (fake), para não depender de rede real nem baixar um Node de verdade.
# Bash puro (sem bats). Rodar com:
#   bash tests/test_node_install.sh

set -uo pipefail

TESTS_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_DIR="$(cd "$TESTS_DIR/.." && pwd)"

# shellcheck source=tests/test_helpers.sh
source "$TESTS_DIR/test_helpers.sh"

NODE_SH="$REPO_DIR/installers/node.sh"
CLAUDE_CODE_SH="$REPO_DIR/installers/claude_code.sh"

# ---------------------------------------------------------------------------
# Fixtures: um nvm.sh stub que implementa só os subcomandos que os installers
# realmente chamam (`install --lts`, `alias default 'lts/*'`, `use default`).
# Cria binários fake de node/npm sob $NVM_DIR/versions/node/<versao>/bin, e um
# npm fake que, quando chamado como `npm install -g @anthropic-ai/claude-code`,
# cria um `claude` fake no mesmo bin dir (para os testes de claude_code.sh).
# ---------------------------------------------------------------------------

write_fake_nvm_stub() {
  local dest="$1"
  cat > "$dest" <<'STUB_EOF'
#!/usr/bin/env bash
NVM_STUB_LTS_VERSION="v20.99.0"

nvm() {
  local sub="${1:-}"
  case "$sub" in
    install)
      local vdir="$NVM_DIR/versions/node/$NVM_STUB_LTS_VERSION/bin"
      mkdir -p "$vdir"
      cat > "$vdir/node" <<'NODE_EOF'
#!/usr/bin/env bash
echo "v20.99.0-stub"
NODE_EOF
      cat > "$vdir/npm" <<'NPM_EOF'
#!/usr/bin/env bash
if [[ "${1:-}" == "install" && "${2:-}" == "-g" && "${3:-}" == "@anthropic-ai/claude-code" ]]; then
  dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
  cat > "$dir/claude" <<'CLAUDE_EOF'
#!/usr/bin/env bash
echo "claude-stub"
CLAUDE_EOF
  chmod +x "$dir/claude"
  exit 0
fi
echo "9.99.9-stub"
NPM_EOF
      chmod +x "$vdir/node" "$vdir/npm"
      return 0
      ;;
    alias)
      if [[ "${2:-}" == "default" ]]; then
        mkdir -p "$NVM_DIR/alias"
        if [[ -x "$NVM_DIR/versions/node/$NVM_STUB_LTS_VERSION/bin/node" ]]; then
          echo "$NVM_STUB_LTS_VERSION" > "$NVM_DIR/alias/default"
          return 0
        fi
        return 1
      fi
      return 1
      ;;
    use)
      local version=""
      if [[ "${2:-}" == "default" ]]; then
        [[ -s "$NVM_DIR/alias/default" ]] || return 1
        version="$(cat "$NVM_DIR/alias/default")"
      elif [[ "${2:-}" == "--lts" ]]; then
        version="$NVM_STUB_LTS_VERSION"
      else
        return 1
      fi
      local bindir="$NVM_DIR/versions/node/$version/bin"
      [[ -x "$bindir/node" ]] || return 1
      export PATH="$bindir:$PATH"
      return 0
      ;;
    *)
      return 1
      ;;
  esac
}
STUB_EOF
}

# git falso: em vez de baixar o nvm, o "checkout" copia o stub acima como nvm.sh
# e o "rev-parse" devolve o commit pedido no "fetch". Sem rede.
write_fake_git() {
  local fake_bin="$1" stub_path="$2" marker="${3:-}"
  cat > "$fake_bin/git" <<GIT_EOF
#!/usr/bin/env bash
${marker:+echo "GIT FOI CHAMADO" >> "$marker"}
dir="\$2"; shift 2
case "\$1" in
  fetch) for a in "\$@"; do sha="\$a"; done; echo "\$sha" > "\$dir/sha" ;;
  checkout) cp "$stub_path" "\$dir/nvm.sh" ;;
  rev-parse) cat "\$dir/sha" ;;
esac
GIT_EOF
  chmod +x "$fake_bin/git"
}

# Roda `installers/node.sh install` com um git falso, deixando $nvm_dir num
# estado "instalado de verdade" (segundo o stub) para outros testes reaproveitarem.
install_stub_node() {
  local home_dir="$1" nvm_dir="$2" stub_path="$3" fake_bin="$4"
  mkdir -p "$fake_bin"
  write_fake_git "$fake_bin" "$stub_path"
  HOME="$home_dir" \
    NVM_DIR="$nvm_dir" \
    SCRIPT_DIR="$REPO_DIR" \
    PATH="$fake_bin:/usr/bin:/bin" \
    "$NODE_SH" install >/dev/null 2>&1
}

echo "== installers/node.sh =="

test_node_clean_install_provides_node_and_npm() {
  local workdir
  workdir="$(mktemp -d)"
  trap 'rm -rf "$workdir"' RETURN

  local home_dir="$workdir/home" nvm_dir="$workdir/nvm" fake_bin="$workdir/bin"
  mkdir -p "$home_dir" "$fake_bin"

  local stub="$workdir/fake_nvm.sh"
  write_fake_nvm_stub "$stub"
  write_fake_git "$fake_bin" "$stub"

  local out exit_code
  out="$(
    HOME="$home_dir" \
    NVM_DIR="$nvm_dir" \
    SCRIPT_DIR="$REPO_DIR" \
    PATH="$fake_bin:/usr/bin:/bin" \
    "$NODE_SH" install 2>&1
  )"
  exit_code=$?
  assert_true "$exit_code" "node.sh install (nvm.sh stub) sai com status 0"

  # check() num subprocesso NOVO, sem o git falso no PATH — prova que o
  # estado instalado é detectável de forma durável, e que check() não precisa
  # de git para funcionar.
  local out2 exit_code2
  out2="$(
    HOME="$home_dir" \
    NVM_DIR="$nvm_dir" \
    SCRIPT_DIR="$REPO_DIR" \
    PATH="/usr/bin:/bin" \
    "$NODE_SH" check 2>&1
  )"
  exit_code2=$?
  assert_true "$exit_code2" "node.sh check retorna 0 depois de um install bem-sucedido, num processo novo"
}

test_node_check_fails_when_only_nvm_present_no_version() {
  local workdir
  workdir="$(mktemp -d)"
  trap 'rm -rf "$workdir"' RETURN

  local home_dir="$workdir/home" nvm_dir="$workdir/nvm"
  mkdir -p "$home_dir" "$nvm_dir"

  # Simula o estado "bugado" de antes desta correção: nvm.sh existe, mas
  # nenhuma versão de node foi instalada/definida como default ainda.
  write_fake_nvm_stub "$nvm_dir/nvm.sh"

  local out exit_code
  out="$(
    HOME="$home_dir" \
    NVM_DIR="$nvm_dir" \
    SCRIPT_DIR="$REPO_DIR" \
    PATH="/usr/bin:/bin" \
    "$NODE_SH" check 2>&1
  )"
  exit_code=$?
  assert_false "$exit_code" \
    "node.sh check retorna != 0 quando só nvm.sh existe, sem versão default (regressão do bug original)"
}

test_node_second_run_does_not_reinstall() {
  local workdir
  workdir="$(mktemp -d)"
  trap 'rm -rf "$workdir"' RETURN

  local home_dir="$workdir/home" nvm_dir="$workdir/nvm" fake_bin="$workdir/bin"
  mkdir -p "$home_dir"

  local stub="$workdir/fake_nvm.sh"
  write_fake_nvm_stub "$stub"
  install_stub_node "$home_dir" "$nvm_dir" "$stub" "$fake_bin"

  # Novo fake_bin/git que, se chamado, grava um marker — simula o que
  # run_installer faz de verdade: só chama `install` se `check` falhar.
  # Aqui chamamos só `check` de novo e provamos que ele nunca invoca git.
  local fake_bin2="$workdir/bin2" marker="$workdir/git_called.marker"
  mkdir -p "$fake_bin2"
  write_fake_git "$fake_bin2" "$stub" "$marker"

  local out exit_code
  out="$(
    HOME="$home_dir" \
    NVM_DIR="$nvm_dir" \
    SCRIPT_DIR="$REPO_DIR" \
    PATH="$fake_bin2:/usr/bin:/bin" \
    "$NODE_SH" check 2>&1
  )"
  exit_code=$?

  assert_true "$exit_code" "node.sh check (segunda chamada) continua saindo com status 0"
  assert_file_absent "$marker" "node.sh check não invoca git (nada a reinstalar)"
}

test_node_clean_install_provides_node_and_npm
test_node_check_fails_when_only_nvm_present_no_version
test_node_second_run_does_not_reinstall

echo
echo "== installers/claude_code.sh (instalador nativo) =="

test_claude_code_native_install() {
  local workdir
  workdir="$(mktemp -d)"
  trap 'rm -rf "$workdir"' RETURN

  local home_dir="$workdir/home" fake_bin="$workdir/bin" repo="$workdir/repo"
  mkdir -p "$home_dir" "$fake_bin" "$repo"
  cp -R "$REPO_DIR/lib" "$REPO_DIR/installers" "$repo/"

  # "Binário" falso do Claude: o `install` dele cria ~/.local/bin/claude, como o real.
  cat > "$workdir/claude-fake" <<'BIN'
#!/bin/sh
mkdir -p "$HOME/.local/bin"
echo "$2" > "$HOME/versao-pedida"
printf '#!/bin/sh\necho claude-stub\n' > "$HOME/.local/bin/claude"
chmod +x "$HOME/.local/bin/claude"
BIN
  printf '#!/bin/sh\ncp "%s" "$3"\n' "$workdir/claude-fake" > "$fake_bin/curl"
  chmod +x "$fake_bin/curl"

  run_claude() {
    HOME="$home_dir" SCRIPT_DIR="$repo" PATH="$fake_bin:/usr/bin:/bin" "$repo/installers/claude_code.sh" "$1" 2>&1
  }

  run_claude check >/dev/null
  assert_false $? "claude_code.sh check retorna != 0 antes de instalar"

  local out
  out="$(run_claude install)"
  assert_false $? "claude_code.sh install recusa binário com checksum diferente"
  assert_file_absent "$home_dir/.local/bin/claude" "nada é instalado quando o checksum não confere"

  # Na cópia do repo, fixa o checksum do binário falso.
  local sha
  sha="$(shasum -a 256 "$workdir/claude-fake" | cut -d' ' -f1)"
  sed -i.bak -E "s/^(CLAUDE_CODE_SHA256_[A-Z0-9]+)=.*/\1=\"$sha\"/" "$repo/lib/versions.sh"

  out="$(run_claude install)"
  assert_true $? "claude_code.sh install sai com status 0 sem precisar de Node"
  assert_contains "$out" "Claude Code: versão " "claude_code.sh install mostra a versão instalada"
  local versao
  versao="$(source "$repo/lib/versions.sh"; echo "$CLAUDE_CODE_VERSION")"
  assert_eq "$versao" "$(cat "$home_dir/versao-pedida")" "pede a versão fixada ao claude install"

  run_claude check >/dev/null
  assert_true $? "claude_code.sh check retorna 0 depois do install (~/.local/bin/claude)"
}

echo
echo "== npm_global_install (ex.: installers/vercel.sh) =="

test_npm_global_install_fails_clearly_without_node() {
  local workdir
  workdir="$(mktemp -d)"
  trap 'rm -rf "$workdir"' RETURN
  mkdir -p "$workdir/home"

  local out exit_code
  out="$(HOME="$workdir/home" NVM_DIR="$workdir/nvm-inexistente" SCRIPT_DIR="$REPO_DIR" \
    PATH="/usr/bin:/bin" "$REPO_DIR/installers/vercel.sh" install 2>&1)"
  exit_code=$?

  assert_false "$exit_code" "vercel.sh install falha sem node/npm disponível"
  assert_contains "$out" "npm não encontrado" "vercel.sh install imprime a mensagem de erro esperada"
  assert_contains "$out" "./setup.sh --only node" "vercel.sh install orienta a rodar o installer node primeiro"
}

test_claude_code_native_install
test_npm_global_install_fails_clearly_without_node

test_suite_summary
exit $?
