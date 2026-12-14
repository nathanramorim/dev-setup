#!/usr/bin/env bash
# Detecção de SO, arquitetura e path do Homebrew.
source "$(dirname "${BASH_SOURCE[0]}")/verified.sh"

os_name() {
  case "$(uname -s)" in
    Darwin) echo "macos" ;;
    Linux) echo "linux" ;;
    *) echo "unknown" ;;
  esac
}

os_arch() {
  case "$(uname -m)" in
    arm64|aarch64) echo "arm64" ;;
    x86_64) echo "x86_64" ;;
    *) echo "unknown" ;;
  esac
}

brew_prefix() {
  if [[ "$(os_arch)" == "arm64" ]]; then
    echo "/opt/homebrew"
  else
    echo "/usr/local"
  fi
}

# Garante no PATH do próprio setup o brew e os diretórios de binários do usuário,
# independente do shell rc (que pode não estar carregado). Sem isso, os checks de
# brew, pnpm, uv, claude e agy falham e o menu mostra instalado como não instalado.
bootstrap_path() {
  local prefix
  prefix="$(brew_prefix)"
  if ! command -v brew >/dev/null 2>&1 && [[ -x "$prefix/bin/brew" ]]; then
    eval "$("$prefix/bin/brew" shellenv)"
  fi
  local dir
  for dir in "$HOME/.local/bin" "${PNPM_HOME:-$HOME/Library/pnpm}/bin" "${PNPM_HOME:-$HOME/Library/pnpm}"; do
    case ":$PATH:" in
      *":$dir:"*) ;;
      *) [[ -d "$dir" ]] && PATH="$dir:$PATH" ;;
    esac
  done
  export PATH
}

ensure_homebrew() {
  if command -v brew >/dev/null 2>&1; then
    return 0
  fi

  if [[ "${DRY_RUN:-false}" == "true" ]]; then
    echo "[dry-run] instalaria: Homebrew"
    return 0
  fi

  echo "Homebrew não encontrado — instalando (instalador no commit ${HOMEBREW_INSTALL_COMMIT:0:7})..."
  local script
  script="$(mktemp)"
  download_verified "https://raw.githubusercontent.com/Homebrew/install/$HOMEBREW_INSTALL_COMMIT/install.sh" \
    256 "$HOMEBREW_INSTALL_SHA256" "$script" || return 1

  if _has_tty; then
    # Interativo: o instalador precisa da senha do sudo (NONINTERACTIVE=1 exige sudo sem senha).
    echo "A instalação do Homebrew precisa de sudo. Digite sua senha de administrador:"
    if ! sudo -v; then
      echo "Erro: sudo indisponível. O usuário precisa ser administrador do macOS." >&2
      return 1
    fi
    /bin/bash "$script" || { echo "Erro: instalação do Homebrew falhou." >&2; return 1; }
  else
    # Sem TTY (CI/pipe): só funciona com sudo sem senha.
    if ! sudo -n true 2>/dev/null; then
      echo "Erro: sem terminal interativo e sem sudo sem senha. Rode ./setup.sh num terminal ou instale o Homebrew manualmente (https://brew.sh)." >&2
      return 1
    fi
    NONINTERACTIVE=1 /bin/bash "$script" || { echo "Erro: instalação do Homebrew falhou." >&2; return 1; }
  fi

  rm -f "$script"

  if [[ ! -x "$(brew_prefix)/bin/brew" ]]; then
    echo "Erro: brew não encontrado em $(brew_prefix) após a instalação." >&2
    return 1
  fi
  eval "$("$(brew_prefix)/bin/brew" shellenv)"
}

_has_tty() { [[ -t 0 ]]; }

# Execução direta (não sourced): imprime o diagnóstico e sai.
if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
  echo "SO=$(os_name) ARCH=$(os_arch) BREW_PREFIX=$(brew_prefix)"
fi
