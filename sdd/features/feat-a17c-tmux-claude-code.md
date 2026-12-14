# feat-a17c — tmux para o Claude Code (PR #17)

**Branch:** `feat/tmux-claude-code` · **Status:** review

## Escopo
`dotfiles/tmux.conf`, TPM e plugins em commits fixos, link pelo `--dotfiles`, item no `--doctor`.

## Critério executável
```bash
bash tests/test_tmux_dotfile.sh && bash tests/test_tmux_plugins.sh && bash tests/test_doctor.sh
```
