#!/usr/bin/env bash
# Restauração da configuração de zsh (dotfiles versionados neste repo).

_dotfiles_backup_and_link() {
  local src="$1" dest="$2"
  local timestamp
  timestamp="$(date +%Y%m%d%H%M%S)"
  local dry="${DRY_RUN:-false}"

  if [[ -e "$dest" || -L "$dest" ]]; then
    if [[ -L "$dest" && "$(readlink "$dest")" == "$src" ]]; then
      echo "[ok] $dest já aponta para $src"
      return 0
    fi

    if [[ "$dry" == "true" ]]; then
      echo "[dry-run] backup: $dest -> $dest.bak.$timestamp"
    else
      mv "$dest" "$dest.bak.$timestamp"
      echo "[backup] $dest -> $dest.bak.$timestamp"
    fi
  fi

  if [[ "$dry" == "true" ]]; then
    echo "[dry-run] link: $dest -> $src"
    return 0
  fi

  ln -s "$src" "$dest"
  echo "[link] $dest -> $src"
}

# Guarda o e-mail do git em ~/.gitconfig.local, que o gitconfig versionado inclui.
# Se já existir um ~/.gitconfig com e-mail, reaproveita esse e-mail.
_dotfiles_git_local() {
  local local_file="$HOME/.gitconfig.local" email=""
  [[ -f "$local_file" ]] && return 0
  if [[ -f "$HOME/.gitconfig" && ! -L "$HOME/.gitconfig" ]]; then
    email="$(git config --file "$HOME/.gitconfig" user.email 2>/dev/null || true)"
  fi
  if [[ "${DRY_RUN:-false}" == "true" ]]; then
    echo "[dry-run] criaria $local_file${email:+ com o e-mail atual}"
    return 0
  fi
  if [[ -n "$email" ]]; then
    git config --file "$local_file" user.email "$email"
    echo "[git] e-mail atual salvo em $local_file"
  else
    echo "[git] defina seu e-mail: git config --file ~/.gitconfig.local user.email voce@exemplo.com"
  fi
}

apply_dotfiles() {
  local repo_dotfiles="$SCRIPT_DIR/dotfiles"

  _dotfiles_git_local
  _dotfiles_backup_and_link "$repo_dotfiles/gitconfig" "$HOME/.gitconfig"

  _dotfiles_backup_and_link "$repo_dotfiles/zshrc" "$HOME/.zshrc"
  _dotfiles_backup_and_link "$repo_dotfiles/p10k.zsh" "$HOME/.p10k.zsh"
  _dotfiles_backup_and_link "$repo_dotfiles/aliases.zsh" "$HOME/.aliases.zsh"
}
