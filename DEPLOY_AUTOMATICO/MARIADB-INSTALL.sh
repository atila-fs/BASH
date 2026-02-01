#!/bin/bash
set -euo pipefail

# ======================
# VARIÁVEIS (env)
# ======================
: "${ROOT_PWD:=sysadmin@4823904832109}"           
: "${DB_NAME:=sysadmin_teste}"             
: "${DB_USER:=sysadmin}"             
: "${DB_USER_PWD:=sysadmin@4823904832109}"        
: "${ALLOW_REMOTE:=true}"    # true/false: bind 0.0.0.0
: "${PORT:=3306}"            # porta do MariaDB

if [[ $EUID -ne 0 ]]; then echo "Execute como root."; exit 1; fi
if [[ -z "${ROOT_PWD}" ]]; then
  echo "Defina ROOT_PWD. Ex.: ROOT_PWD='SenhaForte!' ./mariadb-install.sh"; exit 1
fi

echo "[1/7] Atualizando pacotes..."
apt-get update -y >/dev/null

echo "[2/7] Instalando MariaDB..."
DEBIAN_FRONTEND=noninteractive apt-get install -y mariadb-server mariadb-client >/dev/null

echo "[3/7] Habilitando e iniciando serviço..."
systemctl enable --now mariadb

echo "[4/7] Protegendo instalação (root com senha, remove anon/test)..."
# 4.1 – define senha do root (muda plugin se preciso)
mariadb --protocol=socket -u root -e \
"ALTER USER 'root'@'localhost' IDENTIFIED VIA mysql_native_password USING PASSWORD('${ROOT_PWD}');" \
  || mariadb --protocol=socket -u root -e \
"ALTER USER 'root'@'localhost' IDENTIFIED BY '${ROOT_PWD}';"

# 4.2 – root acessível por loopback TCP
mariadb -u root -p"${ROOT_PWD}" -e \
"CREATE USER IF NOT EXISTS 'root'@'127.0.0.1' IDENTIFIED BY '${ROOT_PWD}';"
mariadb -u root -p"${ROOT_PWD}" -e \
"CREATE USER IF NOT EXISTS 'root'@'::1' IDENTIFIED BY '${ROOT_PWD}';"

# 4.3 – remove anônimos e base test (sem tocar na view mysql.user)
mariadb -u root -p"${ROOT_PWD}" -e \
"DELETE FROM mysql.global_priv WHERE User=''; FLUSH PRIVILEGES;"
mariadb -u root -p"${ROOT_PWD}" -e "DROP DATABASE IF EXISTS test;"

# 4.4 – restringe root a localhost/loopback
mariadb -u root -p"${ROOT_PWD}" -e \
"DELETE FROM mysql.global_priv WHERE User='root' AND Host NOT IN ('localhost','127.0.0.1','::1'); FLUSH PRIVILEGES;"

# 5 – criação opcional de DB/usuário app
if [[ -n "${DB_NAME}" ]]; then
  echo "[5/7] Criando database '${DB_NAME}'..."
  mariadb -u root -p"${ROOT_PWD}" -e \
  "CREATE DATABASE IF NOT EXISTS \`${DB_NAME}\` DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;"
fi

if [[ -n "${DB_USER}" ]]; then
  if [[ -z "${DB_USER_PWD}" ]]; then echo "DB_USER definido sem DB_USER_PWD."; exit 1; fi
  echo "[5/7] Criando usuário '${DB_USER}'..."
  mariadb -u root -p"${ROOT_PWD}" -e \
  "CREATE USER IF NOT EXISTS '${DB_USER}'@'%' IDENTIFIED BY '${DB_USER_PWD}';"
  if [[ -n "${DB_NAME}" ]]; then
    mariadb -u root -p"${ROOT_PWD}" -e \
    "GRANT ALL PRIVILEGES ON \`${DB_NAME}\`.* TO '${DB_USER}'@'%'; FLUSH PRIVILEGES;"
  fi
fi

echo "[6/7] Ajustando bind-address/porta..."
CFG="/etc/mysql/mariadb.conf.d/50-server.cnf"
# Porta
if grep -Eq '^[[:space:]]*port[[:space:]]*=' "$CFG"; then
  sed -ri "s|^[[:space:]]*port[[:space:]]*=.*|port = ${PORT}|" "$CFG"
else
  echo "port = ${PORT}" >> "$CFG"
fi
# Bind
if [[ "${ALLOW_REMOTE}" == "true" ]]; then
  if grep -Eq '^[[:space:]]*bind-address[[:space:]]*=' "$CFG"; then
    sed -ri "s|^[[:space:]]*bind-address[[:space:]]*=.*|bind-address = 0.0.0.0|" "$CFG"
  else
    echo "bind-address = 0.0.0.0" >> "$CFG"
  fi
else
  if grep -Eq '^[[:space:]]*bind-address[[:space:]]*=' "$CFG"; then
    sed -ri "s|^[[:space:]]*bind-address[[:space:]]*=.*|bind-address = 127.0.0.1|" "$CFG"
  else
    echo "bind-address = 127.0.0.1" >> "$CFG"
  fi
fi
systemctl restart mariadb

echo "[7/7] (Opcional) Abrindo firewall (UFW)..."
if command -v ufw >/dev/null 2>&1; then
  if [[ "${ALLOW_REMOTE}" == "true" ]]; then
    ufw allow "${PORT}"/tcp || true
    echo "UFW: porta ${PORT}/tcp liberada."
  else
    echo "UFW: remoto não liberado (ALLOW_REMOTE=false)."
  fi
fi

echo "==============================================="
echo "MariaDB instalado e configurado."
echo "Versão:"
mariadb -u root -p"${ROOT_PWD}" -e "SELECT VERSION();" || true
echo "-----------------------------------------------"
echo "Conexão local (root):"
echo "  mariadb -u root -p"
if [[ -n "${DB_NAME}" && -n "${DB_USER}" ]]; then
  echo "Conexão app (remota se habilitada):"
  echo "  mariadb -h <HOST> -P ${PORT} -u ${DB_USER} -p ${DB_NAME}"
fi
echo "Arquivo de config: ${CFG}"
echo "Bind atual: $(grep -E '^[[:space:]]*bind-address' ${CFG} || true)"
echo "Porta atual: $(grep -E '^[[:space:]]*port' ${CFG} || true)"
echo "==============================================="