#!/bin/bash
set -e

echo "Instalando dependências gnupg e curl..."
sudo apt-get update
sudo apt-get install -y gnupg curl

echo "Verificando versão do Ubuntu:"
lsb_release -a

echo "Adicionando repositório do MongoDB 8.0..."
echo "deb [ arch=amd64,arm64 signed-by=/usr/share/keyrings/mongodb-server-8.0.gpg ] https://repo.mongodb.org/apt/ubuntu jammy/mongodb-org/8.0 multiverse" | sudo tee /etc/apt/sources.list.d/mongodb-org-8.0.list

echo "Importando chave GPG do MongoDB..."
curl -fsSL https://pgp.mongodb.com/server-8.0.asc | gpg --dearmor | sudo tee /usr/share/keyrings/mongodb-server-8.0.gpg > /dev/null

echo "Atualizando lista de pacotes..."
sudo apt-get update

echo "Instalando mongodb-org..."
sudo apt-get install -y mongodb-org

echo "Verificando processo init (deve mostrar 'systemd' ou equivalente):"
ps --no-headers -o comm 1

echo "Iniciando serviço mongod..."
sudo systemctl start mongod

echo "Verificando status do serviço mongod..."
sudo systemctl status mongod --no-pager

echo "Habilitando serviço mongod para iniciar no boot..."
sudo systemctl enable mongod

echo "Instalação e configuração do MongoDB 8.0 concluída."