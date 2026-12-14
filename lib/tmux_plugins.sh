#!/usr/bin/env bash
# TPM e plugins do dotfiles/tmux.conf, cada um fixado num commit (issue #6).
# Para atualizar: troque o commit aqui (git ls-remote https://github.com/<repo> HEAD),
# apague a pasta do plugin em ~/.tmux/plugins e rode ./setup.sh --only tmux.

TMUX_PLUGIN_PINS=(
  "tmux-plugins/tpm 7bdb7ca33c9cc6440a600202b50142f401b6fe21"              # v3.1.0
  "tmux-plugins/tmux-sensible 25cb91f42d020f675bb0a2ce3fbd3a5d96119efa"
  "tmux-plugins/tmux-resurrect cff343cf9e81983d3da0c8562b01616f12e8d548"
  "tmux-plugins/tmux-continuum 0698e8f4b17d6454c71bf5212895ec055c578da0"
  "tmux-plugins/tmux-yank acfd36e4fcba99f8310a7dfb432111c242fe7392"
  "christoomey/vim-tmux-navigator fb217852efb294a50a10507fc8d53709696b6e23"
  "catppuccin/tmux 32d0a8d95d562dd064a62a09d41af136561ae659"
)

tmux_plugins_dir() { echo "$HOME/.tmux/plugins"; }

# Retorna 0 se o TPM e todos os plugins já têm pasta.
tmux_plugins_installed() {
  local pin repo
  for pin in "${TMUX_PLUGIN_PINS[@]}"; do
    repo="${pin%% *}"
    [[ -d "$(tmux_plugins_dir)/${repo##*/}" ]] || return 1
  done
}

# Baixa o repo ($1) no commit ($2) para uma pasta temporária, confere e só então
# move para o destino. Pasta que já existe é preservada.
_tmux_plugin_fetch() {
  local repo="$1" sha="$2" dest tmp
  dest="$(tmux_plugins_dir)/${repo##*/}"
  [[ -d "$dest" ]] && return 0
  mkdir -p "$(tmux_plugins_dir)"
  tmp="$(mktemp -d "$(tmux_plugins_dir)/.baixando.XXXXXX")"
  if git -C "$tmp" init -q \
    && GIT_TERMINAL_PROMPT=0 git -C "$tmp" fetch -q --depth 1 "https://github.com/$repo" "$sha" \
    && git -C "$tmp" checkout -q FETCH_HEAD \
    && [[ "$(git -C "$tmp" rev-parse HEAD)" == "$sha" ]]; then
    mv "$tmp" "$dest"
    echo "[tmux] $repo instalado no commit ${sha:0:7}"
    return 0
  fi
  rm -rf "$tmp"
  echo "[tmux] erro: não foi possível baixar e conferir $repo no commit $sha" >&2
  return 1
}

install_tmux_plugins() {
  local pin
  for pin in "${TMUX_PLUGIN_PINS[@]}"; do
    _tmux_plugin_fetch "${pin%% *}" "${pin##* }" || return 1
  done
}
