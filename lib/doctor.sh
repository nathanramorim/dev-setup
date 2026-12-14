#!/usr/bin/env bash
# Diagnóstico do ambiente: não instala nada, só lista o que precisa de acerto.
# Retorna 1 se houver pendências.

_doctor_pending=0

_doc_ok() { echo "  [ok]       $1"; }
_doc_pend() {
  _doctor_pending=$((_doctor_pending + 1))
  echo "  [pendente] $1"
  echo "             correção: $2"
}

_doc_linked() {
  local name="$1" dest="$HOME/$2" src="$(dotfiles_home)/$3"
  if [[ -L "$dest" && "$(readlink "$dest")" == "$src" ]]; then
    _doc_ok "$name aponta para o dotfile versionado"
  else
    _doc_pend "$name não é o dotfile versionado" "./setup.sh --dotfiles"
  fi
}

run_doctor() {
  _doctor_pending=0
  echo "Diagnóstico do ambiente"
  echo

  echo "Shell e PATH"
  if has_cmd brew; then _doc_ok "brew encontrado"; else _doc_pend "brew não instalado" "./setup.sh --only jq (instala o Homebrew)"; fi
  _doc_linked ".zshrc" ".zshrc" "zshrc"
  _doc_linked ".p10k.zsh" ".p10k.zsh" "p10k.zsh"
  _doc_linked ".aliases.zsh" ".aliases.zsh" "aliases.zsh"
  _doc_linked ".gitconfig" ".gitconfig" "gitconfig"
  _doc_linked ".tmux.conf" ".tmux.conf" "tmux.conf"

  echo
  echo "Terminal"
  if has_cmd brew && brew_cask_installed font-meslo-lg-nerd-font; then
    _doc_ok "fonte MesloLGS Nerd Font instalada"
  else
    _doc_pend "fonte MesloLGS Nerd Font ausente (prompt do Powerlevel10k quebra)" "./setup.sh --only oh_my_zsh"
  fi
  if [[ -d "${ITERM_APP:-/Applications/iTerm.app}" ]]; then
    if [[ -f "$HOME/Library/Application Support/iTerm2/DynamicProfiles/dev-setup.json" ]]; then
      _doc_ok "perfil do iTerm2 dev-setup criado (use-o em Perfis > dev-setup se os ícones não aparecerem)"
    else
      _doc_pend "iTerm2 sem o perfil dev-setup (fonte)" "./setup.sh --dotfiles"
    fi
  fi

  echo
  echo "Homebrew"
  if has_cmd brew && brew tap 2>/dev/null | grep -qx "romkatv/powerlevel10k"; then
    _doc_pend "tap romkatv/powerlevel10k (gera warning de tap não confiável)" "./setup.sh --only oh_my_zsh (remove o tap e reinstala o powerlevel10k pelo core)"
  else
    _doc_ok "sem taps de terceiros desnecessários"
  fi

  if [[ "${1:-}" != "quick" ]]; then
    echo
    echo "Ferramentas do registro"
    local i id missing=""
    for i in "${!TOOL_IDS[@]}"; do
      id="${TOOL_IDS[$i]}"
      [[ -x "$SCRIPT_DIR/installers/$id.sh" ]] || continue
      "$SCRIPT_DIR/installers/$id.sh" check >/dev/null 2>&1 || missing="$missing $id"
    done
    if [[ -n "$missing" ]]; then
      echo "  [info]     não instaladas:$missing"
      echo "             instale com: ./setup.sh --only <id>"
    else
      _doc_ok "todas as ferramentas do registro instaladas"
    fi
  fi

  echo
  if [[ "$_doctor_pending" -eq 0 ]]; then
    echo "Tudo certo."
    return 0
  fi
  echo "$_doctor_pending pendência(s)."
  return 1
}
