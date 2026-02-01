#!/usr/bin/env bash
set -euo pipefail

# Desativa o gerenciamento de REDE pelo cloud-init
# (não remove o cloud-init; só impede que ele sobrescreva config de rede)

CFG_DIR="/etc/cloud/cloud.cfg.d"
CFG_FILE="${CFG_DIR}/99-disable-network-config.cfg"

if [[ $EUID -ne 0 ]]; then
  echo "ERRO: execute como root (sudo)." >&2
  exit 1
fi

echo "[1/4] Criando diretório ${CFG_DIR} (se não existir)..."
mkdir -p "$CFG_DIR"

echo "[2/4] Gravando ${CFG_FILE}..."
cat > "$CFG_FILE" <<'EOF'
# Managed by script: disable cloud-init network config
network: {config: disabled}
EOF

echo "[3/4] Ajustando permissões..."
chmod 0644 "$CFG_FILE"

echo "[4/4] Status:"
echo "Arquivo criado: $CFG_FILE"
echo
echo "Conteúdo:"
cat "$CFG_FILE"

echo
echo "Pronto. O cloud-init não deve mais sobrescrever a configuração de rede."
echo "Recomendação: valide sua config de rede atual (netplan/NetworkManager) antes de rebootar."