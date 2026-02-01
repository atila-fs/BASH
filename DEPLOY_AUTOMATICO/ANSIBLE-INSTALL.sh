#!/bin/bash
set -e

echo "Adicionando o repositório do Ansible..."
sudo apt-add-repository -y ppa:ansible/ansible > /dev/null 2>&1
sleep 3s

echo "Atualizando os pacotes..."
sudo apt update > /dev/null 2>&1
sleep 3s

echo "Instalando o Ansible..."
sudo apt install -y ansible ansible-core > /dev/null 2>&1
sleep 3s

# Criando diretórios necessários
for dir in host-files playbooks certificados gerencia group-vars; do
    echo "Criando o diretório /etc/ansible/${dir}..."
    sudo mkdir -p "/etc/ansible/${dir}"
    sleep 1s
done

# Verifica se os diretórios foram criados corretamente
if [ -d "/etc/ansible/host-files" ] && \
   [ -d "/etc/ansible/playbooks" ] && \
   [ -d "/etc/ansible/certificados" ] && \
   [ -d "/etc/ansible/gerencia" ] && \
   [ -d "/etc/ansible/group-vars" ]; then
    echo "Diretórios criados com sucesso."
    echo "Ansible instalado com sucesso."
else
    echo "Erro ao criar os diretórios."
    echo "Valide a instalação..."
fi