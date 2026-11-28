# feat-d7e1 — Inventário 2026 (troca de notebook)

## Objetivo
Cobrir no dev-setup tudo o que estava instalado no notebook antigo, agrupado por categoria, para o usuário escolher o que instalar.

## Escopo
- Menu e `--list` agrupados por categoria (`TOOL_CATS` em `lib/registry.sh`).
- 26 instaladores novos: go, golangci_lint, azure_cli, azure_func, swa, vercel, railway, claude_desktop, codex, gemini_cli, openclaw, forge_sdd, specify, docker_colima, rancher, jq, ffmpeg, poppler, tmux, gitleaks, osv_scanner, obsidian, brave, chrome, vlc, transmission.
- `claude_code` pelo instalador nativo (`claude.ai/install.sh`), sem npm.
- `dotfiles/gitconfig` com e-mail em `~/.gitconfig.local` (repo público).
- Aliases `scan-segredos` e `scan-vulns` para segurança sob demanda.

## Fora do escopo
Extensões do VS Code e Notion (pedido do usuário); chatin-cli, rea-agents, javascript-obfuscator, Harness Studio, Orca, Web PKI (manual).

## Critério executável
`for t in tests/test_*.sh; do bash $t || exit 1; done` passa, e `./setup.sh --list` mostra as 8 categorias.
