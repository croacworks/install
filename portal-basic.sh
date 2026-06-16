#!/usr/bin/env bash
# portal-basic — bootstrap de instalação
#
# Uso no VPS (como root ou usuário de deploy):
#   bash <(curl -sL https://raw.githubusercontent.com/croacworks/install/main/portal-basic.sh)
#
# O que este script faz:
#   1. Pede dois GitHub Tokens (PATs) — nunca exibidos na tela
#        TOKEN_REPO     → clonar croacworks/portal-basic
#        TOKEN_COMPOSER → instalar croacworks/yii2-basics via Composer
#   2. Clona croacworks/portal-basic usando TOKEN_REPO
#   3. Salva TOKEN_COMPOSER em key.txt (chmod 600)
#   4. Executa install.sh dentro do repositório clonado

set -euo pipefail

DEFAULT_INSTALL_DIR="/opt/portal-basic"

log() {
    printf '[%s] %s\n' "$(date '+%Y-%m-%d %H:%M:%S')" "$1"
}

echo ""
echo "========================================="
echo "  Portal Basic - Bootstrap               "
echo "========================================="
echo ""

# ── 1. Token para clonar o repositório ───────
TOKEN_REPO="${TOKEN_REPO:-}"
if [[ -z "$TOKEN_REPO" ]]; then
    echo "Token 1 — acesso de leitura a: croacworks/portal-basic"
    read -rsp "  GitHub Token (ghp_...): " TOKEN_REPO
    echo ""
fi
if [[ -z "$TOKEN_REPO" ]]; then
    echo "ERROR: Token do repositório não fornecido. Abortando." >&2
    exit 1
fi

# ── 2. Token para o Composer (yii2-basics) ───
TOKEN_COMPOSER="${TOKEN_COMPOSER:-}"
if [[ -z "$TOKEN_COMPOSER" ]]; then
    echo ""
    echo "Token 2 — acesso de leitura a: croacworks/yii2-basics (dependência Composer)"
    read -rsp "  GitHub Token (ghp_...): " TOKEN_COMPOSER
    echo ""
fi
if [[ -z "$TOKEN_COMPOSER" ]]; then
    echo "ERROR: Token do Composer não fornecido. Abortando." >&2
    exit 1
fi

# ── 3. Diretório de instalação ───────────────
INSTALL_DIR="${INSTALL_DIR:-}"
if [[ -z "$INSTALL_DIR" ]]; then
    echo ""
    read -rp "Diretório de instalação [${DEFAULT_INSTALL_DIR}]: " INSTALL_DIR
    INSTALL_DIR="${INSTALL_DIR:-$DEFAULT_INSTALL_DIR}"
fi
# Expandir ~ manualmente (read não faz tilde expansion)
INSTALL_DIR="${INSTALL_DIR/#\~/$HOME}"

# ── 4. Clone ou pull ─────────────────────────
CLONE_URL="https://${TOKEN_REPO}@github.com/croacworks/portal-basic.git"

if [[ -d "$INSTALL_DIR/.git" ]]; then
    log "==> Repositório já existe em ${INSTALL_DIR}. Executando git pull..."
    git -C "$INSTALL_DIR" pull
else
    log "==> Clonando para ${INSTALL_DIR}..."
    git clone "$CLONE_URL" "$INSTALL_DIR"
fi

# ── 5. Salvar token do Composer em key.txt ───
printf '%s' "$TOKEN_COMPOSER" > "$INSTALL_DIR/key.txt"
chmod 600 "$INSTALL_DIR/key.txt"
log "==> Token do Composer salvo em ${INSTALL_DIR}/key.txt"

# ── 6. Executar install.sh ───────────────────
log "==> Iniciando instalação..."
cd "$INSTALL_DIR"
bash ./install.sh
