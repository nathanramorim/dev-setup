# feat/935d-menu-abas-sob-demanda

**Branch:** `feat/935d-menu-abas-sob-demanda`
**Base:** `fix/b103-pos-install-path-dotfiles`
**Status:** `review`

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
- [x] **935d-1** Mover o menu para antes de `ensure_homebrew`; instalar o brew só se alguma ferramenta escolhida precisar (ex.: nvm, pnpm e instaladores oficiais não precisam)
- [x] **935d-2** Rodar `check`/dependências/doctor apenas para as ferramentas selecionadas (doctor completo só via `--doctor`)
- [x] **935d-3** Reescrever `interactive_menu` em abas por categoria (`←/→`/Tab, `↑/↓`, espaço, enter), bash 3.2, sem dependências
- [x] **935d-4** Manter `interactive_menu_numbered` (não TTY) e a ordem de dependências
- [x] **935d-5** Testes via PTY simulado (troca de aba, marcação persistente) e regressão dos testes atuais
- [x] **935d-6** Ferramentas já instaladas aparecem travadas no menu ("[✓] já instalado", não selecionáveis). Conflita com checagem sob demanda: resolver com checks rápidos em paralelo/cache (só `has_cmd`/`brew list`) antes de desenhar o menu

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

## Implementação
- `setup.sh`: menu antes de tudo; `ensure_homebrew` só roda se alguma ferramenta escolhida usar brew (`any_needs_brew`); ao fim roda `run_doctor quick` (sem varrer o registro).
- `lib/registry.sh`: `scan_installed` (checks em paralelo antes do menu, para travar instalados), `tool_needs_brew`, `any_needs_brew`.
- `lib/menu.sh`: abas por categoria (`←/→`/Tab), instalados travados, contador no rodapé; fallback numérico marca instalados.
- `tests/test_menu_tabs.sh` + `.py`: navegação via PTY.

## Pendente de validação em Mac real
Bash 3.2 (testado só em bash 5), tempo do `scan_installed` com todos os checks em paralelo, e o cursor inicial cair em item travado (sem destaque).
