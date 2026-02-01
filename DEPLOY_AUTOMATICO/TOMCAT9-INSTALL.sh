#!/bin/bash
set -euo pipefail

# =========================
# Variáveis
# =========================
TOMCAT_VER="9.0.108"
TOMCAT_DIR="/opt/tomcat"
TOMCAT_TGZ="apache-tomcat-${TOMCAT_VER}.tar.gz"
TOMCAT_URL="https://dlcdn.apache.org/tomcat/tomcat-9/v${TOMCAT_VER}/bin/${TOMCAT_TGZ}"

# garante valor padrão para o nome do serviço
: "${TOMCAT_SVC:=tomcat9}"

# =========================
# 1. Atualizar pacotes
# =========================
echo "[1/9] Atualizando pacotes..."
apt-get update -y

# =========================
# 2. Dependências
# =========================
echo "[2/9] Instalando dependências..."
apt-get install -y curl tar openjdk-11-jdk

# =========================
# 3. Usuário Tomcat
# =========================
echo "[3/9] Criando usuário/grupo tomcat (se necessário)..."
if ! id -u tomcat >/dev/null 2>&1; then
    groupadd tomcat
    useradd -s /bin/false -g tomcat -d ${TOMCAT_DIR} tomcat
fi

# =========================
# 4. Preparar diretório
# =========================
echo "[4/9] Preparando diretório ${TOMCAT_DIR}..."
mkdir -p ${TOMCAT_DIR}

# =========================
# 5. Download
# =========================
echo "[5/9] Baixando Tomcat ${TOMCAT_VER}..."
curl -fSL ${TOMCAT_URL} -o /tmp/${TOMCAT_TGZ}

# =========================
# 6. Instalar
# =========================
echo "[6/9] Instalando Tomcat em ${TOMCAT_DIR}..."
tar -xzf /tmp/${TOMCAT_TGZ} -C /opt
rm -f /tmp/${TOMCAT_TGZ}
ln -sfn /opt/apache-tomcat-${TOMCAT_VER} ${TOMCAT_DIR}

# =========================
# 7. Permissões
# =========================
echo "[7/9] Ajustando permissões..."
chown -R tomcat:tomcat /opt/apache-tomcat-${TOMCAT_VER}
chown -R tomcat:tomcat ${TOMCAT_DIR}

# =========================
# 8. JAVA_HOME
# =========================
echo "[8/9] Detectando JAVA_HOME..."
JAVA_HOME=$(dirname $(dirname $(readlink -f $(which java))))
echo "JAVA_HOME detectado: ${JAVA_HOME}"

# =========================
# 9. Criar serviço systemd
# =========================
echo "[9/9] Criando serviço systemd ${TOMCAT_SVC}..."

cat >/etc/systemd/system/${TOMCAT_SVC}.service <<EOF
[Unit]
Description=Apache Tomcat ${TOMCAT_VER}
After=network.target

[Service]
Type=forking
User=tomcat
Group=tomcat
Environment=JAVA_HOME=${JAVA_HOME}
Environment=CATALINA_HOME=${TOMCAT_DIR}
Environment=CATALINA_BASE=${TOMCAT_DIR}
Environment=CATALINA_PID=${TOMCAT_DIR}/temp/tomcat.pid
Environment='CATALINA_OPTS=-Xms512M -Xmx1024M -server -XX:+UseParallelGC'
Environment='JAVA_OPTS=-Djava.awt.headless=true -Djava.security.egd=file:/dev/./urandom'

ExecStart=${TOMCAT_DIR}/bin/startup.sh
ExecStop=${TOMCAT_DIR}/bin/shutdown.sh

UMask=0007
Restart=always
RestartSec=10
NoNewPrivileges=true
AmbientCapabilities=CAP_NET_BIND_SERVICE

[Install]
WantedBy=multi-user.target
EOF

# Reload systemd e iniciar serviço
systemctl daemon-reload
systemctl enable --now ${TOMCAT_SVC}

echo "====================================="
echo "Tomcat instalado e rodando em ${TOMCAT_DIR}"
echo "Serviço systemd: ${TOMCAT_SVC}"
systemctl --no-pager --full status ${TOMCAT_SVC} || true