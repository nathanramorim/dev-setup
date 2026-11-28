# feat/935d-menu-abas-sob-demanda

**Branch:** `feat/935d-menu-abas-sob-demanda`
**Base:** `fix/b103-pos-install-path-dotfiles`
**Status:** `todo`

## Objetivo
Encurtar o caminho até a seleção e deixar o menu limpo: o menu aparece logo no início, as checagens rodam só para o que foi escolhido, e as opções ficam em abas por categoria.

## Pedido do usuário (literal)
- O menu demora demais para aparecer; fazer a varredura só do que for escolhido.
- Agrupar as aplicações em abas por categoria, sem imprimir tudo de uma vez.

## Critério de conclusão
```bash
./setup.sh                      # menu aparece antes de ensure_homebrew e de qualquer check
# abas: Linguagens, Terminal, Cloud, IA, Containers, Utilitários, Segurança, Apps
# ←/→ (ou Tab) troca de aba; ↑/↓ move; espaço marca; enter confirma tudo
# marcações persistem ao trocar de aba; rodapé mostra total selecionado
./setup.sh --only jq            # sem menu, comportamento inalterado
echo "0" | ./setup.sh           # fallback não TTY preservado
```

## Tarefas
- [ ] **935d-1** Mover o menu para antes de `ensure_homebrew`; instalar o brew só se alguma ferramenta escolhida precisar (ex.: nvm, pnpm e instaladores oficiais não precisam)
- [ ] **935d-2** Rodar `check`/dependências/doctor apenas para as ferramentas selecionadas (doctor completo só via `--doctor`)
- [ ] **935d-3** Reescrever `interactive_menu` em abas por categoria (`←/→`/Tab, `↑/↓`, espaço, enter), bash 3.2, sem dependências
- [ ] **935d-4** Manter `interactive_menu_numbered` (não TTY) e a ordem de dependências
- [ ] **935d-5** Testes via PTY simulado (troca de aba, marcação persistente) e regressão dos testes atuais

## Riscos
- `read -rsn1` no bash 3.2: setas ←/→ são `ESC [ C/D`, mesmo tratamento das atuais.
- Decidir quais ferramentas dispensam o Homebrew (levantar em cada `installers/*.sh`).

## Arquivos prováveis
```
setup.sh
lib/menu.sh
lib/registry.sh
lib/doctor.sh
tests/
```
