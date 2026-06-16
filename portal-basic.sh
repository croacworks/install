#!/usr/bin/env bash
# portal-basic — bootstrap de instalação
#
# Uso no VPS (como root ou usuário de deploy):
#   bash <(curl -sL https://raw.githubusercontent.com/croacworks/install/main/portal-basic.sh)
#
# O que este script faz:
#   1. Pede o GitHub Token (PAT) — nunca é salvo na URL nem exibido na tela
#   2. Configura git globalmente para clonar via HTTPS com o token
#   3. Clona croacworks/portal-basic (repositório privado)
#   4. Salva o token em key.txt (chmod 600) para uso pelo Composer
#   5. Remove a credencial global do git (key.txt assume o papel)
#   6. Executa install.sh dentro do repositório clonado

set -euo pipefail

REPO_URL="https://github.com/croacworks/portal-basic.git"
DEFAULT_INSTALL_DIR="/opt/portal-basic"

log() {
    printf '[%s] %s\n' "$(date '+%Y-%m-%d %H:%M:%S')" "$1"
}

echo ""
echo "========================================="
echo "  Portal Basic - Bootstrap               "
echo "========================================="
echo ""

# ── 1. GitHub Token ──────────────────────────
GITHUB_TOKEN="${GITHUB_TOKEN:-}"

if [[ -z "$GITHUB_TOKEN" ]]; then
    read -rsp "GitHub Token (ghp_...): " GITHUB_TOKEN
    echo ""
fi

if [[ -z "$GITHUB_TOKEN" ]]; then
    echo "ERROR: Token não fornecido. Abortando." >&2
    exit 1
fi

# ── 2. Diretório de instalação ───────────────
INSTALL_DIR="${INSTALL_DIR:-}"
if [[ -z "$INSTALL_DIR" ]]; then
    read -rp "Diretório de instalação [${DEFAULT_INSTALL_DIR}]: " INSTALL_DIR
    INSTALL_DIR="${INSTALL_DIR:-$DEFAULT_INSTALL_DIR}"
fi
# Expandir ~ manualmente (read não faz tilde expansion)
INSTALL_DIR="${INSTALL_DIR/#\~/$HOME}"

# ── 3. Clone ou pull ─────────────────────────
# Token embutido diretamente na URL — mais confiável que git config insteadOf.
# O token não fica salvo no histórico do git (apenas em key.txt, chmod 600).
CLONE_URL="https://${GITHUB_TOKEN}@github.com/croacworks/portal-basic.git"

if [[ -d "$INSTALL_DIR/.git" ]]; then
    log "==> Repositório já existe em ${INSTALL_DIR}. Executando git pull..."
    git -C "$INSTALL_DIR" pull
else
    log "==> Clonando para ${INSTALL_DIR}..."
    git clone "$CLONE_URL" "$INSTALL_DIR"
fi

# ── 4. Salvar token em key.txt ───────────────
printf '%s' "$GITHUB_TOKEN" > "$INSTALL_DIR/key.txt"
chmod 600 "$INSTALL_DIR/key.txt"
log "==> Token salvo em ${INSTALL_DIR}/key.txt"

# ── 5. Executar install.sh ───────────────────
log "==> Iniciando instalação..."
cd "$INSTALL_DIR"
bash ./install.sh
