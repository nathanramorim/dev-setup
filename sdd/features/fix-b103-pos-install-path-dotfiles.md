# fix/b103-pos-install-path-dotfiles

**Branch:** `fix/b103-pos-install-path-dotfiles`
**Base:** `fix/7a62-homebrew-nao-instala`
**Status:** `done`

## Bug reportado
Após o setup num Mac limpo: `claude` não encontrado, prompt do zsh sem tema (Powerlevel10k), warnings repetidos "taps are not trusted" e nenhuma forma de saber o que ficou pendente numa reexecução.

## Causa raiz
- Dotfiles só eram aplicados com `--dotfiles`; o `.zshrc` criado pelo pnpm foi mantido pelo oh my zsh. O `.zshrc` versionado já contém PATH (brew, nvm, `~/.local/bin`) e o tema.
- Tap `romkatv/powerlevel10k` desnecessário (formula `powerlevel10k` está no core) gera o warning de tap não confiável.
- Fonte Nerd Font e perfil do iTerm2 nunca eram configurados.

## Correções
- `setup.sh`: aplica dotfiles ao fim quando `oh_my_zsh` foi selecionado e imprime o diagnóstico.
- `installers/oh_my_zsh.sh`: usa `powerlevel10k` do core e instala `font-meslo-lg-nerd-font`.
- `lib/dotfiles.sh`: `configure_iterm` cria Dynamic Profile com a fonte e o define como padrão.
- `installers/node.sh`: `PROFILE=/dev/null` silencia o "Profile not found" do nvm.
- `lib/doctor.sh` + flag `--doctor`: lista PATH, dotfiles, fonte, perfil, tap e ferramentas ausentes, sem instalar nada.

## Tarefas
- [x] **b103-1** Dotfiles aplicados ao fim do setup
- [x] **b103-2** Remover tap de terceiros
- [x] **b103-3** Fonte Meslo e perfil do iTerm2
- [x] **b103-4** `--doctor` e diagnóstico ao fim da execução
- [x] **b103-5** Testes (`tests/test_doctor.sh`)

## Pendente de validação em Mac real
Nome PostScript da fonte (`MesloLGSNFM-Regular`) e a formula `powerlevel10k` no core.
