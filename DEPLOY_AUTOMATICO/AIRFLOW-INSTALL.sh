#!/bin/bash
set -e

echo "--- ETAPA 1: INSTALANDO DEPENDÊNCIAS DO SISTEMA ---"
apt-get update
apt-get install -y python3-pip build-essential libffi-dev
echo ">>> Dependências do sistema instaladas com sucesso."
echo ""

echo "--- ETAPA 2: CONFIGURANDO O AMBIENTE ---"
mkdir -p /opt/airflow

AIRFLOW_HOME_CONFIG='AIRFLOW_HOME="/opt/airflow"'
if ! grep -qF "$AIRFLOW_HOME_CONFIG" /etc/environment; then
    echo "$AIRFLOW_HOME_CONFIG" >> /etc/environment
    echo ">>> Variável AIRFLOW_HOME configurada em /etc/environment."
else
    echo ">>> Variável AIRFLOW_HOME já está configurada."
fi
export AIRFLOW_HOME="/opt/airflow"
echo ""

echo "--- ETAPA 3: LIMPANDO INSTALAÇÕES ANTERIORES DO AIRFLOW ---"
pip3 list | grep airflow | awk '{print $1}' | xargs pip3 uninstall -y || true
echo ">>> Limpeza concluída."
echo ""

echo "--- ETAPA 4: INSTALANDO AIRFLOW v2.10.5 COM DEPENDÊNCIAS CORRETAS ---"
AIRFLOW_VERSION="2.10.5"
PYTHON_VERSION="3.10" 
CONSTRAINT_URL="https://raw.githubusercontent.com/apache/airflow/constraints-${AIRFLOW_VERSION}/constraints-${PYTHON_VERSION}.txt"

echo "Instalando Airflow ${AIRFLOW_VERSION} com constraints para Python ${PYTHON_VERSION}..."
pip3 install \
    "apache-airflow[fab]==${AIRFLOW_VERSION}" \
    --constraint "${CONSTRAINT_URL}" \
    --no-cache-dir

echo ">>> Airflow v2.10.5 instalado com sucesso no sistema."
echo ""

# --- FINALIZAÇÃO ---
echo "======================================================================="
echo " INSTALAÇÃO CONCLUÍDA COM SUCESSO!"
echo "======================================================================="
echo " O Airflow v2.10.5 está instalado como root."
echo " O AIRFLOW_HOME está configurado para /opt/airflow."
echo ""
echo " IMPORTANTE: Se você for abrir um novo terminal, a variável AIRFLOW_HOME"
echo " pode não estar carregada. Execute 'source /etc/environment' ou"
echo " simplesmente feche e reabra sua sessão."
echo ""
echo " Próximos passos recomendados:"
echo " 1. Inicialize o banco de dados: airflow db migrate"
echo " 2. Crie um usuário admin:     airflow users create --role Admin ..."
echo "======================================================================="