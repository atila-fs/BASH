#!/bin/bash

# Variavel que define o path do arquivo de log
log_file="/var/log/script.log"

# Função para registrar mensagens de log
log_message() {
  local message="$1"
  echo "$(date +'%Y-%m-%d %H:%M:%S') - $message" >> "$log_file"
}

# Inicializar o arquivo de log
> "$log_file"

log_message "Iniciando a instalação do Docker e OpenVidu..."

# Atualizar lista de pacotes
echo "Atualizando a lista de pacotes...."
sudo apt update > /dev/null 2>&1
sleep 3s;

# Verificar o status de cada comando
if [ $? -eq 0 ]; then
  log_message "Lista de pacotes atualizada com sucesso."
else
  log_message "Falha ao atualizar a lista de pacotes."
  log_message "Instalação falhou. Verifique o erro em /var/log/script.log."
  echo "Instalação falhou. Verifique o erro em: $log_file"
  exit 1
fi

# Instalar pacotes necessários
echo "Instalando os pacotes necessários..."
sudo apt install apt-transport-https ca-certificates curl software-properties-common -y > /dev/null 2>&1
sleep 3s;

# Verificar o status de cada comando
if [ $? -eq 0 ]; then
  log_message "Pacotes instalados com sucesso."
else
  log_message "Falha ao instalar os pacotes."
  log_message "Instalação falhou. Verifique o erro em /var/log/script.log."
  echo "Instalação falhou. Verifique o erro em: $log_file"
  exit 1
fi

# Adicionar chave GPG do Docker
echo "Adicionando as chaves GPG do Docker..."
curl -fsSL https://download.docker.com/linux/ubuntu/gpg | sudo apt-key add - 
sleep 3s;

# Verificar o status de cada comando
if [ $? -eq 0 ]; then
  log_message "Chave GPG adicionada com sucesso."
else
  log_message "Falha ao adicionar a chave GPG."
  log_message "Instalação falhou. Verifique o erro em /var/log/script.log."
  echo "Instalação falhou. Verifique o erro em: $log_file"
  exit 1
fi

# Adicionar repositório Docker 
echo "Adicionando o repositorio do Docker..."
sudo add-apt-repository "deb [arch=amd64] https://download.docker.com/linux/ubuntu focal stable" 
sleep 3s;

# Verificar o status de cada comando
if [ $? -eq 0 ]; then
  log_message "Repositorio do docker adicionado com sucesso."
else
  log_message "Falha ao adicionar o repositorio do docker."
  log_message "Instalação falhou. Verifique o erro em /var/log/script.log."
  echo "Instalação falhou. Verifique o erro em: $log_file"
  exit 1
fi

# Atualizar lista de pacotes novamente
echo "Atualizando a lista de pacotes..."
sudo apt update > /dev/null 2>&1
sleep 3s;

# Verificar o status de cada comando
if [ $? -eq 0 ]; then
  log_message "Lista de pacotes atualizada com sucesso."
else
  log_message "Falha ao atualizar a lista de pacotes."
  log_message "Instalação falhou. Verifique o erro em /var/log/script.log."
  echo "Instalação falhou. Verifique o erro em: $log_file"
  exit 1
fi

# Verificar políticas do Docker
echo "Validando as politicas do Docker..."
apt-cache policy docker-ce
sleep 3s;

# Verificar o status de cada comando
if [ $? -eq 0 ]; then
  log_message "Politicas do docker validadas com sucesso."
else
  log_message "Falha ao validar as politicas do Docker."
  log_message "Instalação falhou. Verifique o erro em /var/log/script.log."
  echo "Instalação falhou. Verifique o erro em: $log_file"
  exit 1
fi

# Instalar Docker
echo "Instalando o Docker..."
sudo apt install docker-ce -y > /dev/null 2>&1
sleep 3s;

# Verificar o status de cada comando
if [ $? -eq 0 ]; then
  log_message "Docker instalado com sucesso."
else
  log_message "Falha ao instalar o docker."
  log_message "Instalação falhou. Verifique o erro em /var/log/script.log."
  echo "Instalação falhou. Verifique o erro em: $log_file"
  exit 1
fi

# Verificar status do serviço Docker
echo "Validando o status do serviço..."
sudo systemctl status docker
sleep 3s;

# Verificar o status de cada comando
if [ $? -eq 0 ]; then
  log_message "Serviço do docker validado com sucesso."
else
  log_message "Falha ao validar o serviço do docker."
  log_message "Instalação falhou. Verifique o erro em /var/log/script.log."
  echo "Instalação falhou. Verifique o erro em: $log_file"
  exit 1
fi

# Instalar Docker Compose
echo "Instalando o docker compose..."
sudo curl -L "https://github.com/docker/compose/releases/download/1.26.0/docker-compose-$(uname -s)-$(uname -m)" -o /usr/local/bin/docker-compose 
sudo mv /usr/local/bin/docker-compose /usr/bin/docker-compose 
sudo chmod +x /usr/bin/docker-compose 
sleep 3s;

# Verificar o status de cada comando
if [ $? -eq 0 ]; then
  log_message "Docker compose instalado com sucesso."
else
  log_message "Falha ao instalar o docker compose."
  log_message "Instalação falhou. Verifique o erro em /var/log/script.log."
  echo "Instalação falhou. Verifique o erro em: $log_file"
  exit 1
fi

# Adicionar chave GPG do Docker novamente
echo "Adicionando as chaves GPG do Docker..."
curl -fsSL https://download.docker.com/linux/ubuntu/gpg | sudo apt-key add - 
sleep 3s;

# Verificar o status de cada comando
if [ $? -eq 0 ]; then
  log_message "Chaves GPG do docker adicionadas com sucesso."
else
  log_message "Falha ao adicionar as chaves GPG do docker novamente."
  log_message "Instalação falhou. Verifique o erro em /var/log/script.log."
  echo "Instalação falhou. Verifique o erro em: $log_file"
  exit 1
fi

# Adicionar repositório Docker estável
echo "Adicionando o repositório "estável" do Docker"
sudo add-apt-repository "deb [arch=amd64] https://download.docker.com/linux/ubuntu $(lsb_release -cs) stable" 
sleep 3s;

# Verificar o status de cada comando
if [ $? -eq 0 ]; then
  log_message "Repositorio "stable" do docker adicionado com sucesso."
else
  log_message "Falha ao adicionar o docker stable repository."
  log_message "Instalação falhou. Verifique o erro em /var/log/script.log."
  echo "Instalação falhou. Verifique o erro em: $log_file"
  exit 1
fi

# Mudar para o diretório /opt
echo "Navegando até o diretório /opt"
cd /opt > /dev/null
sleep 3s;

# Baixar e executar o script de instalação do OpenVidu
echo "Efetuando o deploy do openvidu 2.29..."
curl https://s3-eu-west-1.amazonaws.com/aws.openvidu.io/install_openvidu_2.29.0.sh | bash > /dev/null 2>&1
sleep 3s;

# Verificar o status de cada comando
if [ $? -eq 0 ]; then
  log_message "Script de instalação do openvidu executado com sucesso."
else
  log_message "Falha ao executar o script de instalação do openvidu."
  log_message "Instalação falhou. Verifique o erro em /var/log/script.log."
  echo "Instalação falhou. Verifique o erro em: $log_file"
  exit 1
fi

# Criar arquivo vazio .env em /opt/openvidu
echo "Limpando o .env..."
echo > /opt/openvidu/.env
sleep 3s;

# Verificar o status de cada comando
if [ $? -eq 0 ]; then
  log_message "Arquivo .env limpo com sucesso."
else
  log_message "Falha ao limpar o arquivo .env."
  log_message "Instalação falhou. Verifique o erro em /var/log/script.log."
  echo "Instalação falhou. Verifique o erro em: $log_file"
  exit 1
fi

# Inclui o novo conteudo no arquivo .env
echo "Reformulando o arquivo .env..."
sleep 3s;
tee /opt/openvidu/.env <<EOF
# ---------------------- #
# OpenVidu configuration
# ---------------------- #
# Documentation: https://docs.openvidu.io/en/stable/reference-docs/openvidu-config/
# ---------------------- #

DOMAIN_OR_PUBLIC_IP=<domain_valid>
OPENVIDU_SECRET=<strong_pass>
CERTIFICATE_TYPE=owncert
LETSENCRYPT_EMAIL=user@example.com
HTTPS_PORT=443
OPENVIDU_RECORDING=true
OPENVIDU_RECORDING_DEBUG=false
OPENVIDU_RECORDING_PATH=/opt/openvidu/recordings
OPENVIDU_RECORDING_CUSTOM_LAYOUT=/opt/openvidu/custom-layout
OPENVIDU_RECORDING_PUBLIC_ACCESS=false
OPENVIDU_RECORDING_NOTIFICATION=publisher_moderator
OPENVIDU_RECORDING_AUTOSTOP_TIMEOUT=30
OPENVIDU_STREAMS_VIDEO_MAX_RECV_BANDWIDTH=1000
OPENVIDU_STREAMS_VIDEO_MIN_RECV_BANDWIDTH=300
OPENVIDU_STREAMS_VIDEO_MAX_SEND_BANDWIDTH=1000
OPENVIDU_STREAMS_VIDEO_MIN_SEND_BANDWIDTH=300
OPENVIDU_WEBHOOK=false
OPENVIDU_WEBHOOK_EVENTS=[sessionCreated,sessionDestroyed,participantJoined,participantLeft,webrtcConnectionCreated,webrtcConnectionDestroyed,recordingStatusChanged,filterEventDispatched,mediaNodeStatusChanged,nodeCrashed]
OPENVIDU_SESSIONS_GARBAGE_INTERVAL=600
OPENVIDU_SESSIONS_GARBAGE_THRESHOLD=600
OPENVIDU_CDR=false
OPENVIDU_CDR_PATH=/opt/openvidu/cdr

# ---------------------- #

# OPENVIDU_STREAMS_FORCED_VIDEO_CODEC=VP8
# OPENVIDU_STREAMS_ALLOW_TRANSCODING=false
# OPENVIDU_WEBHOOK_ENDPOINT=
# OPENVIDU_WEBHOOK_HEADERS=
# KMS_IMAGE=kurento/kurento-media-server:6.16.0
# KMS_DOCKER_ENV_GST_DEBUG=
# OV_CE_DEBUG_LEVEL=INFO
# JAVA_OPTIONS=-Xms2048m -Xmx4096m -Duser.timezone=UTC
# SUPPORT_DEPRECATED_API=true
# REDIRECT_WWW=false
# WORKER_CONNECTIONS=10240
# ALLOWED_ACCESS_TO_DASHBOARD=198.51.100.1 and ALLOWED_ACCESS_TO_DASHBOARD=198.51.100.0/24
# ALLOWED_ACCESS_TO_DASHBOARD=198.51.100.1, 198.51.100.0/24
# ALLOWED_ACCESS_TO_DASHBOARD=
# ALLOWED_ACCESS_TO_RESTAPI=198.51.100.1 and ALLOWED_ACCESS_TO_RESTAPI=198.51.100.0/24
# ALLOWED_ACCESS_TO_RESTAPI=198.51.100.1, 198.51.100.0/24
# ALLOWED_ACCESS_TO_RESTAPI=

# ---------------------- #
EOF

# Verificar o status de cada comando
if [ $? -eq 0 ]; then
  log_message "Falha ao reformular o arquivo .env."
else
  log_message "Falha ao reformular o arquivo .env."
  log_message "Instalação falhou. Verifique o erro em /var/log/script.log."
  echo "Instalação falhou. Verifique o erro em: $log_file"
  exit 1
fi

# Inicia o serviço do Openvidu
echo "Iniciando o serviço do Openvidu..."
cd /opt/openvidu
./openvidu start 

# Verificar o status de cada comando
if [ $? -eq 0 ]; then
  log_message "Falha ao iniciar o serviço do openvidu"
else
  log_message "Falha ao iniciar o serviço do openvidu."
  log_message "Instalação falhou. Verifique o erro em /var/log/script.log."
  echo "Instalação falhou. Verifique o erro em: $log_file"
  exit 1
fi

  # Verificar se todas as etapas foram bem-sucedidas
if [ $? -eq 0 ]; then
  log_message "Instalação concluída com sucesso!"
  echo "Instalação concluída com sucesso!"
else
  log_message "Instalação falhou. Verifique o erro em $log_file."
  echo "Instalação falhou. Verifique o erro em: $log_file"
fi

# Lembrete 
echo "Lembrar de ajustar o .env com a entrada e pass da respectiva AC. Após o ajuste reiniciar o serviço do Openvidu novamente."