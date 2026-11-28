#!/usr/bin/env bash
# Menu interativo de seleção de ferramentas, em abas por categoria.
# Compatível com bash 3.2: a seleção é uma string " id1 id2 " (sem arrays associativos).
# `INSTALLED` (string " id1 id2 ", opcional) lista o que já está instalado: aparece
# travado e não pode ser marcado.

# Imprime as categorias na ordem do registro, uma por linha, sem repetir.
_menu_cats() {
  local i last="" seen=" "
  for ((i = 0; i < ${#TOOL_CATS[@]}; i++)); do
    case "$seen" in *"|${TOOL_CATS[$i]}|"*) continue ;; esac
    seen="$seen|${TOOL_CATS[$i]}|"
    echo "${TOOL_CATS[$i]}"
  done
}

# Imprime os índices (do registro) das ferramentas da categoria $1, separados por espaço.
_menu_tab_items() {
  local cat="$1" i out=""
  for ((i = 0; i < ${#TOOL_CATS[@]}; i++)); do
    [[ "${TOOL_CATS[$i]}" == "$cat" ]] && out="$out $i"
  done
  echo "$out"
}

_menu_is_installed() { case " ${INSTALLED:-} " in *" $1 "*) return 0 ;; esac; return 1; }

# Desenha a aba atual. Lê `picked`, `tab`, `cursor`, `cats` do escopo da chamadora e
# grava em `drawn` quantas linhas desenhou (para o redesenho).
_menu_draw() {
  local c n=0 label items idx tool mark line total
  line=""
  for c in "${cats[@]}"; do
    if [[ "$c" == "${cats[$tab]}" ]]; then
      line="$line\033[7m $c \033[0m "
    else
      line="$line $c  "
    fi
  done
  printf '%b\n' "$line" >&2
  n=1
  items=($(_menu_tab_items "${cats[$tab]}"))
  local k=0
  for idx in "${items[@]}"; do
    tool="${TOOL_IDS[$idx]}"
    if _menu_is_installed "$tool"; then
      printf '\033[2m  [✓] %-15s %s (já instalado)\033[0m\n' "$tool" "${TOOL_DESCS[$idx]}" >&2
    else
      mark=" "
      case " $picked " in *" $tool "*) mark="x" ;; esac
      if [[ $k -eq $cursor ]]; then
        printf '\033[7m> [%s] %-15s %s\033[0m\n' "$mark" "$tool" "${TOOL_DESCS[$idx]}" >&2
      else
        printf '  [%s] %-15s %s\n' "$mark" "$tool" "${TOOL_DESCS[$idx]}" >&2
      fi
    fi
    k=$((k + 1))
    n=$((n + 1))
  done
  total=$(echo $picked | wc -w | tr -d ' ')
  printf '\033[2m←/→ ou Tab: aba | ↑/↓: mover | espaço: marcar | enter: confirmar | %s selecionada(s)\033[0m\n' "$total" >&2
  drawn=$((n + 1))
}

interactive_menu() {
  # stdin não interativo (pipe/CI): usa o modo por número, que não depende de TTY.
  if [[ ! -t 0 ]]; then
    interactive_menu_numbered
    return
  fi

  local picked="" tab=0 cursor=0 key rest tool drawn=0 count idx
  local cats=() items=()
  while IFS= read -r idx; do cats+=("$idx"); done < <(_menu_cats)
  local ntabs=${#cats[@]}

  echo "Selecione as ferramentas a instalar:" >&2
  _menu_draw
  while true; do
    IFS= read -rsn1 key
    if [[ "$key" == $'\x1b' ]]; then
      # bash 3.2 não suporta timeout fracionário em `read -t`: lê os 2 bytes seguintes direto.
      IFS= read -rsn2 rest
      key="$key$rest"
    fi
    items=($(_menu_tab_items "${cats[$tab]}"))
    count=${#items[@]}
    case "$key" in
      $'\x1b[C'|$'\t') tab=$(( (tab + 1) % ntabs )); cursor=0 ;;
      $'\x1b[D') tab=$(( (tab - 1 + ntabs) % ntabs )); cursor=0 ;;
      $'\x1b[A') cursor=$(( (cursor - 1 + count) % count )) ;;
      $'\x1b[B') cursor=$(( (cursor + 1) % count )) ;;
      ' ')
        tool="${TOOL_IDS[${items[$cursor]}]}"
        if ! _menu_is_installed "$tool"; then
          case " $picked " in
            *" $tool "*) picked="${picked/ $tool/}" ;;
            *) picked="$picked $tool" ;;
          esac
        fi
        ;;
      '') break ;;
    esac
    printf '\033[%dA\033[J' "$drawn" >&2
    _menu_draw
  done

  echo "$picked"
}

# Fallback: seleção digitando o número do item (usado quando stdin não é TTY).
interactive_menu_numbered() {
  local picked="" choice tool i mark last

  while true; do
    echo >&2
    echo "Selecione as ferramentas a instalar (número para marcar/desmarcar, 0 para concluir):" >&2
    i=1
    last=""
    for tool in "${TOOL_IDS[@]}"; do
      if [[ "${TOOL_CATS[$((i - 1))]}" != "$last" ]]; then
        last="${TOOL_CATS[$((i - 1))]}"
        printf '  %s\n' "$last" >&2
      fi
      mark=" "
      case " $picked " in
        *" $tool "*) mark="x" ;;
      esac
      if _menu_is_installed "$tool"; then mark="✓"; fi
      printf '  %2d) [%s] %-15s %s%s\n' "$i" "$mark" "$tool" "$(tool_desc "$tool")" \
        "$(_menu_is_installed "$tool" && echo ' (já instalado)')" >&2
      i=$((i + 1))
    done
    printf '  %2d) concluir seleção\n' 0 >&2
    read -rp "> " choice

    if [[ "$choice" == "0" ]]; then
      break
    fi
    if [[ "$choice" =~ ^[0-9]+$ ]] && (( choice >= 1 && choice <= ${#TOOL_IDS[@]} )); then
      tool="${TOOL_IDS[$((choice - 1))]}"
      if _menu_is_installed "$tool"; then
        echo "$tool já está instalado." >&2
        continue
      fi
      case " $picked " in
        *" $tool "*) picked="${picked/ $tool/}" ;;
        *) picked="$picked $tool" ;;
      esac
    else
      echo "Opção inválida: $choice" >&2
    fi
  done

  echo "$picked"
}
