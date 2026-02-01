#!/bin/bash

set -e

echo "🚨 ATENÇÃO: Este script vai REMOVER COMPLETAMENTE o Gitea do sistema."
read -p "Deseja continuar? (digite 'SIM' para confirmar): " confirm

if [[ "$confirm" != "SIM" ]]; then
  echo "❌ Cancelado."
  exit 1
fi

echo "[1/6] Parando serviço do Gitea (se existir)..."
sudo systemctl stop gitea.service || true
sudo systemctl disable gitea.service || true
sudo rm -f /etc/systemd/system/gitea.service
sudo systemctl daemon-reexec
sudo systemctl daemon-reload

echo "[2/6] Removendo Snap do Gitea (se existir)..."
if snap list | grep -q gitea; then
  sudo snap remove --purge gitea
fi

echo "[3/6] Removendo binário e diretórios..."
sudo rm -rf /usr/local/bin/gitea
sudo rm -rf /etc/gitea
sudo rm -rf /var/lib/gitea
sudo rm -rf /var/log/gitea

echo "[4/6] Removendo usuário e grupo gitea..."
sudo userdel -r gitea 2>/dev/null || true
sudo groupdel gitea 2>/dev/null || true

echo "[5/6] Apagando banco de dados e usuário do MariaDB..."
read -p "Deseja remover o banco de dados e usuário do Gitea no MariaDB? (s/N): " remove_db

if [[ "$remove_db" == "s" || "$remove_db" == "S" ]]; then
  sudo mariadb <<EOF
DROP DATABASE IF EXISTS giteadb;
DROP USER IF EXISTS 'gitea'@'localhost';
FLUSH PRIVILEGES;
EOF
  echo "✅ Banco de dados removido."
else
  echo "⚠️ Banco de dados e usuário preservados."
fi

echo "[6/6] Limpeza concluída ✅"