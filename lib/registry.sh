#!/usr/bin/env bash
# Registro de ferramentas instaláveis pelo CLI.
# Contrato de cada installers/<tool>.sh: aceita "check" (exit 0 = já instalado)
# ou "install" (idempotente) como único argumento.
#
# Compatível com bash 3.2 (padrão do macOS): sem arrays associativos (`declare -A`),
# por isso os ids e as descrições ficam em dois arrays indexados paralelos.

TOOL_IDS=(
  node
  pnpm
  dotnet
  uv
  go
  golangci_lint
  oh_my_zsh
  iterm2
  tmux
  gh
  jq
  azure_cli
  azure_func
  swa
  vercel
  railway
  claude_code
  claude_desktop
  codex
  gemini_cli
  antigravity
  openclaw
  forge_sdd
  specify
  docker_colima
  rancher
  ffmpeg
  poppler
  gitleaks
  osv_scanner
  vscode
  dbeaver
  bruno
  obsidian
  brave
  chrome
  vlc
  transmission
)
TOOL_DESCS=(
  "Node.js LTS (via nvm)"
  "pnpm"
  ".NET SDK"
  "uv (Python, no lugar do pip)"
  "Go"
  "golangci-lint (linter de Go)"
  "oh-my-zsh + Powerlevel10k + plugins"
  "iTerm2"
  "tmux"
  "GitHub CLI"
  "jq (JSON no terminal)"
  "Azure CLI (az)"
  "Azure Functions Core Tools (func)"
  "Azure Static Web Apps CLI (swa)"
  "Vercel CLI"
  "Railway CLI"
  "Claude Code CLI (instalador nativo)"
  "App Claude desktop"
  "OpenAI Codex CLI"
  "Gemini CLI"
  "Antigravity CLI"
  "OpenClaw"
  "Forge SDD CLI"
  "Spec Kit (specify)"
  "Docker + Colima (sem interface)"
  "Rancher Desktop (com interface)"
  "FFmpeg completo"
  "Poppler (PDF no terminal)"
  "gitleaks (segredos em repos, sob demanda)"
  "osv-scanner (dependências vulneráveis, sob demanda)"
  "VS Code"
  "DBeaver"
  "Bruno (API/E2E)"
  "Obsidian"
  "Brave Browser"
  "Google Chrome"
  "VLC"
  "Transmission"
)
# Categoria de cada ferramenta (mesma ordem; o menu agrupa por ela).
TOOL_CATS=(
  "Linguagens"
  "Linguagens"
  "Linguagens"
  "Linguagens"
  "Linguagens"
  "Linguagens"
  "Terminal"
  "Terminal"
  "Terminal"
  "Terminal"
  "Terminal"
  "Cloud"
  "Cloud"
  "Cloud"
  "Cloud"
  "Cloud"
  "IA"
  "IA"
  "IA"
  "IA"
  "IA"
  "IA"
  "IA"
  "IA"
  "Containers"
  "Containers"
  "Utilitários"
  "Utilitários"
  "Segurança"
  "Segurança"
  "Apps"
  "Apps"
  "Apps"
  "Apps"
  "Apps"
  "Apps"
  "Apps"
  "Apps"
)

# Dependências de cada ferramenta (mesma ordem; ids separados por espaço).
# O setup instala essas antes, mesmo que você não tenha marcado.
TOOL_DEPS=(
  ""
  ""
  ""
  ""
  ""
  "go"
  ""
  ""
  ""
  ""
  ""
  ""
  ""
  "node"
  "node"
  ""
  ""
  ""
  "node"
  "node"
  ""
  "node"
  "node"
  "uv"
  ""
  ""
  ""
  ""
  ""
  ""
  ""
  ""
  ""
  ""
  ""
  ""
  ""
  ""
)

# Imprime a descrição do id em $1, ou retorna 1 se o id não existir.
tool_desc() {
  local id="$1" i
  for i in "${!TOOL_IDS[@]}"; do
    if [[ "${TOOL_IDS[$i]}" == "$id" ]]; then
      echo "${TOOL_DESCS[$i]}"
      return 0
    fi
  done
  return 1
}

list_tools() {
  echo "Ferramentas disponíveis:"
  local i last=""
  for i in "${!TOOL_IDS[@]}"; do
    if [[ "${TOOL_CATS[$i]}" != "$last" ]]; then
      last="${TOOL_CATS[$i]}"
      printf '\n  %s\n' "$last"
    fi
    if [[ -n "${TOOL_DEPS[$i]}" ]]; then
      printf '    %-15s %s (precisa de: %s)\n' "${TOOL_IDS[$i]}" "${TOOL_DESCS[$i]}" "${TOOL_DEPS[$i]}"
    else
      printf '    %-15s %s\n' "${TOOL_IDS[$i]}" "${TOOL_DESCS[$i]}"
    fi
  done
}

# Imprime as dependências do id em $1 (pode ser vazio).
tool_deps() {
  local id="$1" i
  for i in "${!TOOL_IDS[@]}"; do
    if [[ "${TOOL_IDS[$i]}" == "$id" ]]; then
      echo "${TOOL_DEPS[$i]}"
      return 0
    fi
  done
  return 1
}

# Recebe os ids escolhidos e imprime a lista final, com as dependências antes
# de quem precisa delas e sem repetir nada. Avisa no stderr o que entrou a mais.
# Compatível com bash 3.2: o "conjunto" de já vistos é uma string " a b c ".
resolve_with_deps() {
  local _seen=" " _order="" tool
  _resolve_visit() {
    local t="$1" parent="${2:-}" dep
    case "$_seen" in *" $t "*) return 0 ;; esac
    _seen="$_seen$t "
    for dep in $(tool_deps "$t" 2>/dev/null); do
      _resolve_visit "$dep" "$t"
    done
    if [[ -n "$parent" ]]; then
      echo "[dependência] $t (necessário para $parent)" >&2
    fi
    _order="$_order $t"
  }
  for tool in "$@"; do
    _resolve_visit "$tool"
  done
  echo "$_order"
}

# Imprime a categoria do id em $1, ou retorna 1 se o id não existir.
tool_cat() {
  local id="$1" i
  for i in "${!TOOL_IDS[@]}"; do
    if [[ "${TOOL_IDS[$i]}" == "$id" ]]; then
      echo "${TOOL_CATS[$i]}"
      return 0
    fi
  done
  return 1
}

run_installer() {
  local tool="$1"
  local script="$SCRIPT_DIR/installers/$tool.sh"
  local desc

  if ! desc="$(tool_desc "$tool")"; then
    echo "[skip] '$tool' não é uma ferramenta reconhecida (veja --list)" >&2
    return 1
  fi

  if [[ ! -x "$script" ]]; then
    echo "[erro] installer não encontrado ou não executável: $script" >&2
    return 1
  fi

  if "$script" check; then
    echo "[ok] $tool já instalado — nada a fazer"
    return 0
  fi

  if [[ "${DRY_RUN:-false}" == "true" ]]; then
    echo "[dry-run] instalaria: $tool ($desc)"
    return 0
  fi

  echo "[instalando] $tool ($desc)..."
  "$script" install
}

# Retorna 0 se o installer do id usa o Homebrew (o brew só é instalado se alguém precisar).
tool_needs_brew() {
  grep -q 'brew' "$SCRIPT_DIR/installers/$1.sh" 2>/dev/null
}

# Retorna 0 se algum dos ids recebidos precisa do Homebrew.
any_needs_brew() {
  local t
  for t in "$@"; do
    tool_needs_brew "$t" && return 0
  done
  return 1
}

# Roda o `check` de todos os installers em paralelo e imprime os ids já instalados,
# separados por espaço. Bash 3.2: jobs em background + `wait`, resultado em arquivos.
scan_installed() {
  local dir id i out=""
  dir="$(mktemp -d)"
  for id in "${TOOL_IDS[@]}"; do
    [[ -x "$SCRIPT_DIR/installers/$id.sh" ]] || continue
    ( "$SCRIPT_DIR/installers/$id.sh" check >/dev/null 2>&1 && : > "$dir/$id" ) &
  done
  wait
  for id in "${TOOL_IDS[@]}"; do
    [[ -e "$dir/$id" ]] && out="$out $id"
  done
  rm -rf "$dir"
  echo "$out"
}
