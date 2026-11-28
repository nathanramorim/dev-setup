# fix/7a62-homebrew-nao-instala

**Branch:** `fix/7a62-homebrew-nao-instala`
**Base:** `main`
**Status:** `done`

## Bug reportado
Em máquina macOS sem Homebrew, `./setup.sh` aborta na instalação do brew:

```
Homebrew não encontrado — instalando...
==> Running in non-interactive mode because `$NONINTERACTIVE` is set.
==> Checking for `sudo` access...
Insufficient permissions to install Homebrew to "/opt/homebrew".
```

## Causa raiz
`ensure_homebrew` (lib/detect_os.sh:38-39) roda o instalador com `NONINTERACTIVE=1`. Nesse modo o instalador não pede senha e exige sudo sem senha (`sudo -n`), o que um usuário comum no Mac não tem. Resultado: falha e o setup não continua.

## Abordagem
- Remover `NONINTERACTIVE=1` quando houver TTY (`[[ -t 0 ]]`), deixando o instalador pedir a senha do sudo.
- Antes, rodar `sudo -v` com mensagem orientando o usuário; abortar com erro claro se falhar.
- Manter `NONINTERACTIVE=1` apenas sem TTY (CI), com aviso de que exige sudo sem senha.
- Checar o retorno do instalador e do `brew shellenv`; sair com código != 0 e mensagem acionável.
- Preservar `--dry-run` e compatibilidade com bash 3.2.

## Critério de conclusão
```bash
# macOS sem brew, usuário admin com senha
./setup.sh
# esperado: pede a senha do sudo, instala o Homebrew em /opt/homebrew e segue o fluxo
# sem TTY e sem sudo sem senha: erro claro, exit != 0
./setup.sh --dry-run   # inalterado
```

## Tarefas
- [x] **7a62-1** Ajustar `ensure_homebrew` em `lib/detect_os.sh` (sudo -v, TTY vs não TTY, checagem de erro)
- [x] **7a62-2** Teste com mock de `curl`/`sudo`/`brew` em `tests/`
- [x] **7a62-3** Validar `bash -n` e `--dry-run`

## Arquivos prováveis
```
lib/detect_os.sh
tests/
```
