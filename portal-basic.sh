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

# ── 3. Configurar git para clonar via HTTPS com token ──
log "==> Configurando autenticação git..."
git config --global url."https://${GITHUB_TOKEN}@github.com/".insteadOf "https://github.com/"
git config --global url."https://${GITHUB_TOKEN}@github.com/".insteadOf "git@github.com:"

# ── 4. Clone ou pull ─────────────────────────
if [[ -d "$INSTALL_DIR/.git" ]]; then
    log "==> Repositório já existe em ${INSTALL_DIR}. Executando git pull..."
    git -C "$INSTALL_DIR" pull
else
    log "==> Clonando ${REPO_URL} → ${INSTALL_DIR}..."
    git clone "$REPO_URL" "$INSTALL_DIR"
fi

# ── 5. Salvar token em key.txt ───────────────
printf '%s' "$GITHUB_TOKEN" > "$INSTALL_DIR/key.txt"
chmod 600 "$INSTALL_DIR/key.txt"
log "==> Token salvo em ${INSTALL_DIR}/key.txt"

# ── 6. Remover credencial global do git ──────
git config --global --unset-all "url.https://${GITHUB_TOKEN}@github.com/.insteadOf" 2>/dev/null || true

# ── 7. Executar install.sh ───────────────────
log "==> Iniciando instalação..."
cd "$INSTALL_DIR"
bash ./install.sh
