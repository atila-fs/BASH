#!/bin/bash

set -e

echo "Instalando PIP3..."
apt install python3-pip -y

echo "Instalando dependências Python..."

pip install \
  sqlalchemy \
  psycopg2-binary \
  passlib \
  fastapi \
  python-jose \
  "pydantic[email]" \
  pymupdf

echo "Instalação concluída."