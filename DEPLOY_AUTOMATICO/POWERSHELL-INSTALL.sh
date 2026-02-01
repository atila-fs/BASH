#!/bin/bash
set -e

echo "Baixando pacotes..."
wget -q https://packages.microsoft.com/config/ubuntu/20.04/packages-microsoft-prod.deb -O packages-microsoft-prod.deb > /dev/null 

echo "Descompactando..."
sudo dpkg -i packages-microsoft-prod.deb > /dev/null

echo "Atualizando pacotes..."
sudo apt-get update 

echo "Instalando powershell..."
sudo apt-get install -y powershell

echo "Segue a versão instalada: "
pwsh -v 