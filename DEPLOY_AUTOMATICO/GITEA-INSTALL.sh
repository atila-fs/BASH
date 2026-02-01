#!/bin/bash

set -e

# ==== CONFIGURAÇÕES ====
GITEA_USER="gitea"
GITEA_DB="giteadb"
GITEA_DB_USER="gitea"
GITEA_DB_PASS="gitea@828"

# ==== INSTALAR DEPENDÊNCIAS ====
echo "[+] Instalando dependências..."
sudo apt update
sudo apt install -y git mariadb-server mariadb-client wget

# ==== CRIAR BANCO E USUÁRIO ====
echo "[+] Configurando banco de dados MariaDB..."
sudo mariadb <<EOF
CREATE DATABASE IF NOT EXISTS ${GITEA_DB} CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;
CREATE USER IF NOT EXISTS '${GITEA_DB_USER}'@'localhost' IDENTIFIED BY '${GITEA_DB_PASS}';
GRANT ALL PRIVILEGES ON ${GITEA_DB}.* TO '${GITEA_DB_USER}'@'localhost';
FLUSH PRIVILEGES;
EOF

# ==== CRIAR USUÁRIO E DIRETÓRIOS ====
echo "[+] Criando usuário e diretórios do Gitea..."
sudo adduser --system --group --disabled-password --home /var/lib/gitea --shell /bin/bash ${GITEA_USER}
sudo mkdir -p /etc/gitea /var/lib/gitea /var/log/gitea
sudo chown -R ${GITEA_USER}:${GITEA_USER} /etc/gitea /var/lib/gitea /var/log/gitea
sudo chmod -R 750 /etc/gitea /var/lib/gitea /var/log/gitea

# ==== INSTALAR BINÁRIO DO GITEA ====
echo "[+] Baixando e instalando Gitea..."
sudo wget -O /tmp/gitea https://dl.gitea.io/gitea/1.21.11/gitea-1.21.11-linux-amd64
mv /tmp/gitea /usr/local/bin/gitea
sudo chmod +x /usr/local/bin/gitea

# ==== CRIAR SERVIÇO SYSTEMD ====
echo "[+] Criando serviço systemd para Gitea..."
sudo tee /etc/systemd/system/gitea.service > /dev/null <<EOF
[Unit]
Description=Gitea
After=network.target

[Service]
RestartSec=2s
Type=simple
User=${GITEA_USER}
Group=${GITEA_USER}
WorkingDirectory=/var/lib/gitea/
ExecStart=/usr/local/bin/gitea web --config /etc/gitea/app.ini
Restart=always
Environment=USER=${GITEA_USER} HOME=/var/lib/gitea GITEA_WORK_DIR=/var/lib/gitea

[Install]
WantedBy=multi-user.target
EOF

# ==== INICIAR SERVIÇO ====
echo "[+] Ativando Gitea..."
sudo systemctl daemon-reload
sudo systemctl enable --now gitea

echo ""
echo "==========================================="
echo "✅ Gitea instalado com sucesso!"
echo "Acesse: http://<SEU-IP>:3000"
echo "Configure no navegador usando:"
echo "- Banco: ${GITEA_DB}"
echo "- Usuário: ${GITEA_DB_USER}"
echo "- Senha: ${GITEA_DB_PASS}"
echo "==========================================="