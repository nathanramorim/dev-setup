<p align="center">
  <img src="docs/banner.svg" alt="dev-setup — CLI para reinstalar seu ambiente de dev sem sofrimento" width="100%">
</p>

# dev-setup

<p align="center">
  <a href="https://github.com/nathanramorim/dev-setup/releases"><img alt="versão" src="https://img.shields.io/github/v/tag/nathanramorim/dev-setup?label=vers%C3%A3o&color=2563eb"></a>
  <img alt="macOS" src="https://img.shields.io/badge/macOS-arm64%20%2F%20Intel-16a34a">
</p>


## O que é isso? (em bom português)

Formatei meu Mac. Aí veio a pergunta de sempre: "e agora, vou instalar tudo de novo, um por um?" Node, VS Code, GitHub CLI, dbeaver, configurar o zsh bonitinho de novo... só de pensar deu preguiça.

Então fiz esse CLI. Ele te pergunta o que você quer instalar (ou instala tudo de uma vez, se preferir) e cuida do resto sozinho — sem você precisar lembrar o nome de cada ferramenta ou o comando de instalação de cada uma.

Não precisa entender de programação para usar: é só rodar um comando no Terminal e escolher nas setinhas o que você quer. Se você é dev (ou tá virando um), isso aqui resolve o básico pra você já sair feliz e produtivo no seu Mac novo/formatado.

## Uso

```bash
./setup.sh                        # menu interativo de seleção
./setup.sh --list                 # lista as ferramentas disponíveis
./setup.sh --about                # mostra o banner do autor
./setup.sh --all                  # instala tudo, sem menu
./setup.sh --only node,gh,vscode  # instala só o que for passado (ids de --list)
./setup.sh --dry-run --only node  # mostra o que seria feito, sem instalar
./setup.sh --dotfiles             # restaura a configuração de zsh (com backup automático)
./setup.sh --help                 # ajuda
```

## Ferramentas cobertas

No menu as ferramentas aparecem agrupadas por categoria. Você marca só o que quiser.

| Categoria | id | Ferramenta |
|---|---|---|

Todo instalador é idempotente: rodar duas vezes seguidas não falha nem reinstala.

### Dependências

Se você marcar uma ferramenta que precisa de outra, o setup instala a outra antes e avisa na tela. Exemplo: marcou `vercel`, ele instala o `node` primeiro.

| Ferramenta | Precisa de |
|---|---|
| `swa`, `vercel`, `codex`, `gemini_cli`, `openclaw`, `forge_sdd` | `node` |
| `specify` | `uv` |
| `golangci_lint` | `go` |
| todas as que vêm do Homebrew | Homebrew (instalado sozinho no começo) |

O resto não depende de nada: `tmux`, `oh_my_zsh` e os apps rodam em qualquer terminal, com ou sem iTerm2. O `./setup.sh --list` mostra o "precisa de" ao lado de cada ferramenta.

### Segurança sob demanda

O `gitleaks` e o `osv-scanner` não ficam rodando sozinhos. Depois de instalar, rode quando quiser, dentro de qualquer repo:

```bash
scan-segredos   # gitleaks: procura senha, token e chave no histórico do repo
scan-vulns      # osv-scanner: procura dependência com vulnerabilidade conhecida
```

### Git

`./setup.sh --dotfiles` também liga o `~/.gitconfig` ao `dotfiles/gitconfig`. O seu e-mail fica em `~/.gitconfig.local`, fora deste repo público. Se já existir um `~/.gitconfig` com e-mail, ele é copiado para lá sozinho.

### tmux para o Claude Code

O instalador `tmux` instala também o TPM (gerenciador de plugins) e os plugins, cada um num commit fixo (`lib/tmux_plugins.sh`). O `./setup.sh --dotfiles` liga o `~/.tmux.conf` ao `dotfiles/tmux.conf`, com backup do que já existir.

A configuração foi pensada para usar o Claude Code dentro do tmux:

- **Shift+Enter quebra a linha:** `extended-keys` em `csi-u`.
- **Esc sem atraso:** `escape-time 0`, para interromper o Claude na hora.
- **Rolagem e cópia:** 100 mil linhas de histórico, mouse ligado e cópia para o clipboard do macOS.
- **Aviso no fim da tarefa:** o tmux marca a janela quando o Claude toca o sino. Para isso, escolha "terminal bell" em `/config` no Claude Code.

Plugins: `tmux-sensible`, `tmux-resurrect` e `tmux-continuum` (salvam e restauram as sessões e reabrem o `claude`; para voltar à conversa, use `claude --resume`), `tmux-yank`, `vim-tmux-navigator` (Ctrl+h/j/k/l entre painéis) e o tema `catppuccin`.

Atalhos (o prefixo é `Ctrl+b`): `prefix |` e `prefix -` dividem o painel na mesma pasta, `prefix r` recarrega a configuração.

Como o `vim-tmux-navigator` usa Ctrl+h/j/k/l, o tmux captura essas teclas fora do Vim. No Claude Code, quebre a linha com Shift+Enter (e não com Ctrl+j).

Para atualizar um plugin, troque o commit em `lib/tmux_plugins.sh`, apague a pasta dele em `~/.tmux/plugins` e rode `./setup.sh --only tmux`. Não use `prefix U`: os plugins ficam parados no commit fixado.

### Fica de fora (instale na mão)

Itens sem instalação automática ou de uso privado: `chatin-cli` (repo privado), `rea-agents`, `javascript-obfuscator`, Harness Studio, Orca e o Lacuna Web PKI (certificado digital).

## Versões fixadas e verificação

Nada do que o setup baixa fora do Homebrew é executado direto da internet (`curl | sh`). A versão e o checksum (ou o commit) de cada item estão em [`lib/versions.sh`](lib/versions.sh), e a versão aparece na tela durante a instalação. Se o download falhar ou o conteúdo não bater, a instalação para sem executar nada.

| Item | Como é conferido |
|---|---|
| Homebrew (instalador) | commit + SHA-256 do `install.sh` |
| oh-my-zsh, nvm | commit do git |
| pnpm, uv (sem Homebrew), Claude Code | versão + SHA-256 |
| Antigravity | versão + SHA-512 |
| Spec Kit | commit do git |
| Forge SDD, Codex, Gemini CLI, OpenClaw, Vercel, SWA | versão do pacote npm |

### Exceções

- **Fórmulas e casks do Homebrew** (inclusive o tap `azure/functions`): o Homebrew escolhe a versão e confere o que baixa. O instalador do Homebrew, mesmo fixado, clona o Homebrew atual.
- **Dependências transitivas** de pacotes npm e Python: a versão principal é fixa, as dependências dela não.
- **Node.js:** `nvm install --lts` instala a LTS vigente; o nvm confere o checksum do Node.
- **Atualização automática:** Claude Code, Antigravity, pnpm e oh-my-zsh podem se atualizar depois de instalados. A versão fixada vale para a instalação.
- **Confiança no primeiro registro:** os checksums foram calculados ou copiados das publicações oficiais (GitHub Releases, manifestos do Claude Code e do Antigravity) quando a versão foi fixada. Não há conferência de assinatura.

### Como atualizar uma versão

1. Pegue a versão nova na página oficial do projeto.
2. Pegue o checksum publicado (`digest` na release do GitHub, `manifest.json` do Claude Code, manifesto do Antigravity) ou baixe o arquivo e rode `shasum -a 256 arquivo`. Para itens por commit, use `git ls-remote https://github.com/<repo> <tag ou HEAD>`.
3. Leia as mudanças, atualize `lib/versions.sh` e rode os testes em `tests/`.

## Estrutura

```
setup.sh              entry point
lib/detect_os.sh       SO, arquitetura e path do Homebrew
lib/common.sh          helpers de brew/command usados pelos installers
lib/cli_args.sh         parsing de flags
lib/menu.sh             menu interativo
lib/registry.sh         registro de ferramentas + orquestração
lib/banner.sh           banner de abertura
lib/dotfiles.sh         restauração de dotfiles (symlink + backup)
installers/<tool>.sh    um instalador por ferramenta (contrato: `check`/`install`)
dotfiles/               .zshrc, .p10k.zsh, aliases e .gitconfig versionados
```

## Adicionando um novo instalador

1. Crie `installers/<id>.sh` seguindo o contrato dos demais (`check` retorna 0 se já instalado; `install` instala de forma idempotente).
2. Adicione `<id>` em `TOOL_IDS`, a descrição em `TOOL_DESCS`, a categoria em `TOOL_CATS` e as dependências em `TOOL_DEPS`, em `lib/registry.sh` (arrays paralelos — o projeto evita `declare -A` para manter compatibilidade com o bash 3.2 do macOS).
3. `chmod +x installers/<id>.sh`.
4. Rode os testes: `for t in tests/test_*.sh; do bash $t; done` (o `test_registry.sh` confere se o id novo está completo).


## Versões

| Versão | Novidades |
|---|---|
| 0.2.0 | Menu por categoria, 26 ferramentas novas (cloud, IA, containers, segurança e apps), Claude Code pelo instalador nativo `.gitconfig` nos dotfiles e instalação automática das dependências. |
| 0.1.0 | Primeira versão: menu interativo e instaladores idempotentes para o essencial de um Mac novo. |

## Compatibilidade

Testado no bash 3.2 (padrão de fábrica do macOS) e macOS arm64 (Apple Silicon). Os paths do Homebrew são resolvidos dinamicamente (`/opt/homebrew` em arm64, `/usr/local` em Intel).

## Sugestões e contato

Tem uma ideia, achou um bug ou quer sugerir uma ferramenta nova? Abre uma [issue](../../issues) aqui no repo.

Também dá pra me encontrar no LinkedIn — tem um resumo rápido de quem eu sou aqui: https://tremdelinks.vercel.app/nathan-amorim
