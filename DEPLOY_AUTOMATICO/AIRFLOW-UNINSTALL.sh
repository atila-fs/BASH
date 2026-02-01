#!/bin/bash
set -e

# --- ETAPA 1: DETERMINAR O USUÁRIO E LIMPAR PACOTES PYTHON ---
EFFECTIVE_USER=${SUDO_USER:-$(whoami)}
USER_HOME=$(getent passwd "$EFFECTIVE_USER" | cut -d: -f6)

echo "--- ETAPA 1: Desinstalando todos os pacotes Python do Airflow para o usuário '$EFFECTIVE_USER'... ---"
sudo -u "$EFFECTIVE_USER" pip3 list | grep airflow | awk '{print $1}' | xargs sudo -u "$EFFECTIVE_USER" pip3 uninstall -y || echo "Nenhum pacote Airflow encontrado para desinstalar. Continuando."
echo ">>> Pacotes Python removidos."
echo ""

# --- ETAPA 2: REVERTER ARQUIVOS DE CONFIGURAÇÃO DO SHELL ---
echo "--- ETAPA 2: Revertendo alterações nos arquivos de ambiente... ---"
BASHRC_FILE="$USER_HOME/.bashrc"
ENV_FILE="/etc/environment"

if [ -f "$BASHRC_FILE" ]; then
    echo "Limpando $BASHRC_FILE..."
    sed -i '/export PATH="\$HOME\/\.local\/bin:\$PATH"/d' "$BASHRC_FILE"
    echo ">>> $BASHRC_FILE revertido."
fi

# Remove a linha AIRFLOW_HOME do /etc/environment
echo "Limpando $ENV_FILE..."
grep -v 'AIRFLOW_HOME' "$ENV_FILE" > /tmp/environment.tmp
mv /tmp/environment.tmp "$ENV_FILE"
chmod 644 "$ENV_FILE"
echo ">>> $ENV_FILE revertido."
echo ""

# --- ETAPA 3: REMOVER DIRETÓRIOS DO AIRFLOW ---
echo "--- ETAPA 3: Removendo o diretório /opt/airflow... ---"
if [ -d "/opt/airflow" ]; then
    rm -rf /opt/airflow
    echo ">>> Diretório /opt/airflow removido."
else
    echo ">>> Diretório /opt/airflow não encontrado."
fi
echo ""

# --- ETAPA 4: DESINSTALAR DEPENDÊNCIAS DO SISTEMA ---
echo "--- ETAPA 4: Removendo dependências de compilação... ---"
apt-get purge -y build-essential libffi-dev
apt-get autoremove -y
echo ">>> Dependências do sistema removidas."
echo ""

# --- FINALIZAÇÃO ---
echo "======================================================================="
echo " ROLLBACK COMPLETO!"
echo "======================================================================="
echo " O sistema foi revertido ao estado anterior à instalação do Airflow."
echo " IMPORTANTE: Por favor, feche este terminal e abra um novo"
echo " para que todas as alterações de ambiente sejam efetivadas."
echo "======================================================================="