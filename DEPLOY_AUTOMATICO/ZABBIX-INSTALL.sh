#!/bin/bash
set -e

echo "Ajustando dependencias..."
echo "deb http://security.ubuntu.com/ubuntu focal-security main" | sudo tee /etc/apt/sources.list.d/focal-security.list
sudo apt-get update
sudo apt-get install libssl1.1

echo "Baixando o agente Zabbix2..."
sudo wget https://repo.zabbix.com/zabbix/6.0/ubuntu/pool/main/z/zabbix-release/zabbix-release_6.0-4+ubuntu22.04_all.deb
sleep 3s;

echo "Descompactando o Zabbix agente2..."
sudo dpkg -i zabbix-release_6.0-4+ubuntu22.04_all.deb
sleep 3s;

echo "Atualizando os pacotes..."
sudo apt update
sleep 3s;

echo "Instalando o Zabbix agente2..."
sudo apt install -y zabbix-agent2
sleep 3s;

echo "Reiniciando o serviço..."
sudo systemctl restart zabbix-agent2
sleep 3s;

echo "Habilitando o serviço..."
sudo systemctl enable zabbix-agent2
sleep 3s;

echo "Ajustando o Zabbix.conf..."
sudo sed -i "s/^Server=127\.0\.0\.1$/Server=20.51.186.52/" /etc/zabbix/zabbix_agent2.conf
sleep 3s;
sudo sed -i "s/^ServerActive=127\.0\.0\.1$/ServerActive=20.51.186.52/" /etc/zabbix/zabbix_agent2.conf
sleep 3s;

# Obter o hostname da máquina
hostname=$(hostname)

# Atualizar o campo Hostname no arquivo de configuração
sudo sed -i "s/^Hostname=Zabbix server$/Hostname=$hostname/" /etc/zabbix/zabbix_agent2.conf
sleep 3s;

# Verificação e mensagens de sucesso/erro
if [ -d "/etc/zabbix" ] && sudo systemctl status zabbix-agent2 && [ $? -eq 0 ]; then
    echo "Zabbix Agente instalado com sucesso."
else
    echo "Erro ao instalar o Zabbix Agente."
fi