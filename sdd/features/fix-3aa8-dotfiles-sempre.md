# fix/3aa8-dotfiles-sempre

**Branch:** `fix/3aa8-dotfiles-sempre`
**Base:** `main`
**Status:** `done`

## Bug reportado
Zsh sem tema ao rodar o setup de novo: os dotfiles só eram aplicados com `oh_my_zsh` selecionado, e os links apontavam para a pasta de Downloads (quebram se ela for apagada ou trocada). Com `--dotfiles` funcionou.

## Correção
- `setup.sh`: aplica dotfiles ao fim de toda execução (flag `--no-dotfiles` para pular).
- `lib/dotfiles.sh`: copia para `~/.dev-setup/dotfiles` e linka de lá.
- `lib/doctor.sh`: confere os links contra o local estável.
- `tests/test_dotfiles_stable.sh` (novo): link sobrevive à remoção da pasta de origem.
