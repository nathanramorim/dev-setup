# fix/ade0-tap-e-path

**Branch:** `fix/ade0-tap-e-path`
**Base:** `feat/935d-menu-abas-sob-demanda`
**Status:** `done`

## Bugs reportados (teste do menu em abas)
1. `--doctor` aponta o tap `romkatv/powerlevel10k` como pendente mesmo com o powerlevel10k instalado.
2. `pnpm: command not found` em terminal novo, mesmo após instalar.
3. `antigravity` reinstalado a cada execução ("já instalado" não detectado).

## Causas
1. Sobra de execução com versão antiga do setup (que adicionava o tap). A correção sugerida (`brew reinstall` + `untap`) falha: o untap recusa enquanto há fórmula instalada do tap.
2. pnpm 12 instala binários em `$PNPM_HOME/bin`; o `.zshrc` versionado só adicionava `$PNPM_HOME`.
3. `check` procurava o comando `antigravity`, mas o binário é `agy` (em `~/.local/bin`, fora do PATH do subprocesso).

## Correções
- `installers/oh_my_zsh.sh`: `check` falha com o tap legado; `install` desinstala a fórmula, faz `untap` e reinstala pelo core.
- `lib/doctor.sh`: sugere `./setup.sh --only oh_my_zsh`.
- `dotfiles/zshrc`: PATH inclui `$PNPM_HOME/bin` e `$PNPM_HOME`.
- `installers/antigravity.sh`: `check` reconhece `agy`.
- `tests/test_legacy_tap.sh` (novo).

## Pendente de validação em Mac real
Rodar `./setup.sh --only oh_my_zsh` com o tap legado e conferir que o warning some; `pnpm --version` em terminal novo.
