# fix-6 — instaladores sem `curl | sh` (issue #6)

**Branch:** `fix/6-instaladores-verificados` · **Status:** review

## Escopo
Versão e checksum/commit fixos (`lib/versions.sh`) para tudo que é instalado fora do Homebrew; exceções no README.

## Critério executável
```bash
bash tests/test_homebrew_install.sh && bash tests/test_node_install.sh
! grep -rnE 'curl[^|]*\| *(ba)?sh|sh -c "\$\(curl' installers lib
```
