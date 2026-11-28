#!/usr/bin/env bash
# Detecção de SO, arquitetura e path do Homebrew.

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

ensure_homebrew() {
  if command -v brew >/dev/null 2>&1; then
    return 0
  fi

  if [[ "${DRY_RUN:-false}" == "true" ]]; then
    echo "[dry-run] instalaria: Homebrew"
    return 0
  fi

  echo "Homebrew não encontrado — instalando..."
  local url="https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh"
  local script
  if ! script="$(curl -fsSL "$url")"; then
    echo "Erro: falha ao baixar o instalador do Homebrew." >&2
    return 1
  fi

  if _has_tty; then
    # Interativo: o instalador precisa da senha do sudo (NONINTERACTIVE=1 exige sudo sem senha).
    echo "A instalação do Homebrew precisa de sudo. Digite sua senha de administrador:"
    if ! sudo -v; then
      echo "Erro: sudo indisponível. O usuário precisa ser administrador do macOS." >&2
      return 1
    fi
    /bin/bash -c "$script" || { echo "Erro: instalação do Homebrew falhou." >&2; return 1; }
  else
    # Sem TTY (CI/pipe): só funciona com sudo sem senha.
    if ! sudo -n true 2>/dev/null; then
      echo "Erro: sem terminal interativo e sem sudo sem senha. Rode ./setup.sh num terminal ou instale o Homebrew manualmente (https://brew.sh)." >&2
      return 1
    fi
    NONINTERACTIVE=1 /bin/bash -c "$script" || { echo "Erro: instalação do Homebrew falhou." >&2; return 1; }
  fi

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
