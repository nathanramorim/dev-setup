# fix/72b4-iterm-fonte-nao-aplicada

**Branch:** `fix/72b4-iterm-fonte-nao-aplicada`
**Base:** `fix/b103-pos-install-path-dotfiles`
**Status:** `done`

## Bug reportado
Fonte Meslo instalada, mas o prompt do Powerlevel10k mostra caixas no lugar dos ícones.

## Causa provável (não confirmada em Mac real)
O setup rodou dentro do próprio iTerm2. Com o app aberto, o `defaults write` do perfil padrão é sobrescrito e as janelas ficam na fonte antiga; o perfil dev-setup existe, mas não é o ativo.

## Correção
- `configure_iterm`: perfil herda do Default; detecta iTerm2 aberto e orienta ativar o perfil (Perfis > dev-setup); avisa se a fonte não está em ~/Library/Fonts.
- `--doctor`: dica sobre o perfil.

## Validar no Mac
Se o perfil dev-setup ativo ainda mostrar caixas, o nome PostScript da fonte (`MesloLGSNFM-Regular`) está errado: conferir em Settings > Profiles > Text.
