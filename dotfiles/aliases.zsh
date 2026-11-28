# Aliases pessoais (importados do .zshrc real do usuário)

alias ll='ls -la'
alias update='brew update && brew upgrade'
alias python=python3

# Segurança sob demanda (instale gitleaks e osv_scanner pelo setup.sh)
alias scan-segredos='gitleaks git . --no-banner --redact'
alias scan-vulns='osv-scanner scan -r .'
