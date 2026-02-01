#!/bin/bash
set -e

echo "Parando containers Docker..."
sudo systemctl stop docker || true
sudo systemctl stop docker.socket || true

echo "Removendo pacotes Docker..."
sudo apt-get purge -y docker-ce docker-ce-cli containerd.io docker-compose-plugin docker.io docker-compose

echo "Removendo dependências não mais necessárias..."
sudo apt-get autoremove -y

echo "Removendo diretórios Docker (containers, imagens, volumes, redes)..."
sudo rm -rf /var/lib/docker
sudo rm -rf /var/lib/containerd

echo "Removendo arquivos binários do docker-compose (se instalados manualmente)..."
sudo rm -f /usr/local/bin/docker-compose
sudo rm -f /usr/bin/docker-compose

echo "Removendo arquivos de configuração restantes..."
sudo rm -rf /etc/docker
sudo rm -rf ~/.docker

echo "Finalizado. Docker e Docker Compose foram removidos do sistema."