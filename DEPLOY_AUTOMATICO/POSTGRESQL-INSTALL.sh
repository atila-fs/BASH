#!/bin/bash

set -e

# === INSTALL === #

# S.O
echo "Atualizando pacotes e instalando utilitários básicos..."
apt update && apt upgrade -y > /dev/null 2>&1
apt install -y curl wget unzip git gnupg2 software-properties-common lsb-release ca-certificates apt-transport-https ufw > /dev/null 2>&1
sleep 1s

# PostgreSQL
echo "Instalando PostgreSQL 17.5..."
sh -c 'echo "deb http://apt.postgresql.org/pub/repos/apt $(lsb_release -cs)-pgdg main" > /etc/apt/sources.list.d/pgdg.list' > /dev/null 2>&1
wget --quiet -O - https://www.postgresql.org/media/keys/ACCC4CF8.asc | gpg --dearmor -o /etc/apt/trusted.gpg.d/pgdg.gpg > /dev/null 2>&1
apt update > /dev/null 2>&1
apt install -y postgresql-17 > /dev/null 2>&1
sleep 1s

echo "Validando ambiente configurado..."
sleep 1s

# === VALIDATE === #

# PostgreSQL
pgv=$(psql -V 2>/dev/null | grep -oP "17\.5")
 if [[ $pgv ]]; then
  echo "✅ PostgreSQL 17.5 instalado"
 else
  echo "❌ PostgreSQL 17.5 não encontrado ou psql não disponível"
 fi