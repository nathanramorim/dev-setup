#!/usr/bin/env bash
# oh-my-zsh — framework de configuração de zsh (usado pelos dotfiles versionados).
set -euo pipefail
SCRIPT_DIR="${SCRIPT_DIR:-$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)}"
source "$SCRIPT_DIR/lib/common.sh"
source "$SCRIPT_DIR/lib/verified.sh"

# Tap de terceiros que versões antigas do setup adicionavam (gera warning de tap não confiável).
has_legacy_p10k_tap() { brew tap 2>/dev/null | grep -qx "romkatv/powerlevel10k"; }

check() {
  ! has_legacy_p10k_tap \
    && [[ -d "$HOME/.oh-my-zsh" ]] \
    && brew_formula_installed powerlevel10k \
    && brew_formula_installed zsh-autosuggestions \
    && brew_formula_installed zsh-syntax-highlighting \
    && brew_cask_installed font-meslo-lg-nerd-font
}

install() {
  if [[ ! -d "$HOME/.oh-my-zsh" ]]; then
    echo "oh-my-zsh: commit ${OH_MY_ZSH_COMMIT:0:7}"
    git_fetch_pinned ohmyzsh/ohmyzsh "$OH_MY_ZSH_COMMIT" "$HOME/.oh-my-zsh" master
  fi
  if has_legacy_p10k_tap; then
    # A fórmula instalada veio do tap; o untap recusa enquanto ela existir. Reinstala pelo core.
    brew uninstall powerlevel10k 2>/dev/null || true
    brew untap romkatv/powerlevel10k
  fi
  brew_formula_installed powerlevel10k || brew_install_formula powerlevel10k
  brew_formula_installed zsh-autosuggestions || brew_install_formula zsh-autosuggestions
  brew_formula_installed zsh-syntax-highlighting || brew_install_formula zsh-syntax-highlighting
  # Fonte com glifos que o Powerlevel10k usa (sem ela o prompt aparece quebrado).
  brew_cask_installed font-meslo-lg-nerd-font || brew_install_cask font-meslo-lg-nerd-font
}

case "${1:-}" in
  check) check ;;
  install) install ;;
  *) echo "uso: $0 {check|install}" >&2; exit 2 ;;
esac
