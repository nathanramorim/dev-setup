# shellcheck shell=bash
# Download e clone conferidos: nada é executado nem instalado se não bater.
source "$(dirname "${BASH_SOURCE[0]}")/versions.sh"

# download_verified <url> <256|512> <sha esperado> <destino>
download_verified() {
  local url="$1" algo="$2" expected="$3" dest="$4" actual
  if ! curl -fsSL -o "$dest" "$url"; then
    rm -f "$dest"
    echo "Erro: falha ao baixar $url" >&2
    return 1
  fi
  actual="$(shasum -a "$algo" "$dest" | cut -d' ' -f1)"
  if [[ "$actual" != "$expected" ]]; then
    rm -f "$dest"
    echo "Erro: o checksum SHA-$algo de $url não confere. Nada foi executado." >&2
    echo "  esperado: $expected" >&2
    echo "  obtido:   $actual" >&2
    return 1
  fi
}

# git_fetch_pinned <owner/repo> <commit> <destino> <branch local>
# Baixa só o commit fixado, confere e só então cria o destino.
git_fetch_pinned() {
  local repo="$1" sha="$2" dest="$3" branch="$4" tmp
  mkdir -p "$(dirname "$dest")"
  tmp="$(mktemp -d "$dest.baixando.XXXXXX")"
  if git -C "$tmp" init -q \
    && git -C "$tmp" remote add origin "https://github.com/$repo.git" \
    && GIT_TERMINAL_PROMPT=0 git -C "$tmp" fetch -q --depth 1 origin "$sha" \
    && git -C "$tmp" checkout -q -b "$branch" FETCH_HEAD \
    && [[ "$(git -C "$tmp" rev-parse HEAD)" == "$sha" ]]; then
    # Deixa o branch acompanhando o origin, para a atualização do próprio projeto funcionar.
    git -C "$tmp" update-ref "refs/remotes/origin/$branch" "$sha"
    git -C "$tmp" config "branch.$branch.remote" origin
    git -C "$tmp" config "branch.$branch.merge" "refs/heads/$branch"
    mv "$tmp" "$dest"
    return 0
  fi
  rm -rf "$tmp"
  echo "Erro: não foi possível baixar e conferir $repo no commit $sha" >&2
  return 1
}

# Imprime $1 em arm64 e $2 em x86_64.
by_arch() {
  case "$(uname -m)" in
    arm64|aarch64) echo "$1" ;;
    x86_64) echo "$2" ;;
    *) echo "Erro: arquitetura sem suporte: $(uname -m)" >&2; return 1 ;;
  esac
}
