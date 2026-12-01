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

# Local estável dos dotfiles: os links do $HOME apontam para cá, não para a pasta
# de onde o setup rodou (ex.: Downloads), que o usuário pode apagar ou mover.
dotfiles_home() { echo "${DEV_SETUP_HOME:-$HOME/.dev-setup}/dotfiles"; }

_dotfiles_sync() {
  local dest
  dest="$(dotfiles_home)"
  if [[ "${DRY_RUN:-false}" == "true" ]]; then
    echo "[dry-run] copiaria dotfiles para $dest"
    return 0
  fi
  mkdir -p "$dest"
  cp -R "$SCRIPT_DIR/dotfiles/." "$dest/"
  echo "[dotfiles] copiados para $dest"
}

apply_dotfiles() {
  _dotfiles_sync
  local repo_dotfiles
  repo_dotfiles="$(dotfiles_home)"

  _dotfiles_git_local
  _dotfiles_backup_and_link "$repo_dotfiles/gitconfig" "$HOME/.gitconfig"

  _dotfiles_backup_and_link "$repo_dotfiles/zshrc" "$HOME/.zshrc"
  _dotfiles_backup_and_link "$repo_dotfiles/p10k.zsh" "$HOME/.p10k.zsh"
  _dotfiles_backup_and_link "$repo_dotfiles/aliases.zsh" "$HOME/.aliases.zsh"
  _dotfiles_backup_and_link "$repo_dotfiles/tmux.conf" "$HOME/.tmux.conf"
  install_tmux_plugins

  configure_iterm
}

# Instala os plugins do tmux.conf quando o TPM já existe (idempotente).
install_tmux_plugins() {
  local tpm="$HOME/.tmux/plugins/tpm/bin/install_plugins"
  [[ -x "$tpm" ]] || return 0
  if [[ "${DRY_RUN:-false}" == "true" ]]; then
    echo "[dry-run] instalaria os plugins do tmux"
    return 0
  fi
  "$tpm" >/dev/null 2>&1 && echo "[tmux] plugins instalados" || echo "[tmux] aviso: falha ao instalar plugins (rode prefix + I no tmux)" >&2
}

# Perfil do iTerm2 com a fonte Nerd Font, definido como padrão (idempotente).
# Usa Dynamic Profiles: não mexe no plist de preferências do usuário.
configure_iterm() {
  [[ -d "/Applications/iTerm.app" ]] || return 0
  local dir="$HOME/Library/Application Support/iTerm2/DynamicProfiles"
  local file="$dir/dev-setup.json"
  local guid="dev-setup-0001"
  if [[ "${DRY_RUN:-false}" == "true" ]]; then
    echo "[dry-run] criaria perfil do iTerm2 em $file (fonte MesloLGS Nerd Font)"
    return 0
  fi
  mkdir -p "$dir"
  cat > "$file" <<EOF
{
  "Profiles": [
    {
      "Name": "dev-setup",
      "Guid": "$guid",
      "Dynamic Profile Parent Name": "Default",
      "Normal Font": "MesloLGSNFM-Regular 14",
      "Use Non-ASCII Font": false
    }
  ]
}
EOF
  defaults write com.googlecode.iterm2 "Default Bookmark Guid" -string "$guid" 2>/dev/null || true
  if [[ ! -f "$HOME/Library/Fonts/MesloLGSNerdFontMono-Regular.ttf" ]]; then
    echo "[iterm2] aviso: fonte MesloLGSNerdFontMono não encontrada em ~/Library/Fonts" >&2
  fi
  if pgrep -x iTerm2 >/dev/null 2>&1; then
    # Com o iTerm2 aberto, ele sobrescreve o perfil padrão e as janelas atuais mantêm a fonte antiga.
    echo "[iterm2] perfil dev-setup criado. Com o iTerm2 aberto, ative-o: menu Perfis > dev-setup"
    echo "         (ou Settings > Profiles > dev-setup > Other Actions > Set as Default) e abra uma janela nova."
  else
    echo "[iterm2] perfil dev-setup (MesloLGS Nerd Font Mono 14) definido como padrão"
  fi
}
