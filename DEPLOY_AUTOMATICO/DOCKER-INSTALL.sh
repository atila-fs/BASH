#!/bin/bash
set -e

echo "Atualizando a lista de pacotes..."
sudo apt update

# ---
## Verificando e instalando dependências
# ---
if ! dpkg -s apt-transport-https ca-certificates curl software-properties-common gnupg >/dev/null 2>&1; then
    echo "Instalando pacotes necessários para HTTPS e repositórios..."
    sudo apt install -y apt-transport-https ca-certificates curl software-properties-common gnupg
else
    echo "Pacotes de dependências já instalados. Pulando esta etapa."
fi

# ---
## Verificando e adicionando a chave GPG do Docker
# ---
if [ ! -f "/usr/share/keyrings/docker-archive-keyring.gpg" ]; then
    echo "Adicionando a chave GPG oficial do Docker..."
    curl -fsSL https://download.docker.com/linux/ubuntu/gpg | sudo gpg --dearmor -o /usr/share/keyrings/docker-archive-keyring.gpg
else
    echo "Chave GPG do Docker já existe. Pulando esta etapa."
fi

# ---
## Verificando e adicionando o repositório do Docker
# ---
if [ ! -f "/etc/apt/sources.list.d/docker.list" ] || ! grep -q "download.docker.com/linux/ubuntu" /etc/apt/sources.list.d/docker.list; then
    echo "Adicionando o repositório oficial do Docker para $(lsb_release -cs)..."
    echo "deb [arch=amd64 signed-by=/usr/share/keyrings/docker-archive-keyring.gpg] https://download.docker.com/linux/ubuntu $(lsb_release -cs) stable" | \
      sudo tee /etc/apt/sources.list.d/docker.list > /dev/null
    echo "Atualizando a lista de pacotes com o novo repositório..."
    sudo apt update
else
    echo "Repositório do Docker já adicionado. Pulando esta etapa."
fi

# ---
## Verificando e instalando o Docker Engine
# ---
if ! command -v docker &> /dev/null; then
    echo "Instalando Docker Engine..."
    sudo apt install -y docker-ce docker-ce-cli containerd.io
else
    echo "Docker Engine já instalado. Pulando esta etapa."
fi

# ---
## Habilitando e verificando o serviço Docker
# ---
if ! sudo systemctl is-active --quiet docker; then
    echo "Habilitando e iniciando o serviço Docker..."
    sudo systemctl enable docker
    sudo systemctl start docker
else
    echo "Serviço Docker já habilitado e em execução."
fi

echo "Verificando status do serviço Docker..."
sudo systemctl status docker --no-pager

# ---
## Verificando e instalando o Docker Compose
# ---
if ! command -v docker-compose &> /dev/null; then
    echo "Instalando Docker Compose..."
    # Recomendo usar uma versão mais recente do Docker Compose, como a 2.x (plugin do Docker CLI)
    # ou a última 1.x se houver alguma razão específica.
    # A versão 1.26.0 é antiga. Vou manter a que você usou, mas considere atualizar.
    sudo curl -L "https://github.com/docker/compose/releases/download/1.26.0/docker-compose-$(uname -s)-$(uname -m)" -o /usr/local/bin/docker-compose
    sudo chmod +x /usr/local/bin/docker-compose
else
    echo "Docker Compose já instalado. Pulando esta etapa."
fi

echo "Versão do Docker Compose instalada:"
docker-compose --version

echo "Script concluído com sucesso!"