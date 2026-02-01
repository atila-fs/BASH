#!/bin/bash

# Criar um backup de segurança do arquivo de configuração que vai ser alterado
cp /etc/apt/apt.conf.d/20auto-upgrades /home/safeweb/

# Valida se as configurações de atualização automatica estão habilitadas
apt-config dump APT::Periodic::Update-Package-Lists
apt-config dump APT::Periodic::Unattended-Upgrade
sleep 3s;

# Desabilita as atualizações automaticas
sed -i 's/APT::Periodic::Update-Package-Lists "1";/APT::Periodic::Update-Package-Lists "0";/' /etc/apt/apt.conf.d/20auto-upgrades
sed -i 's/APT::Periodic::Unattended-Upgrade "1";/APT::Periodic::Unattended-Upgrade "0";/' /etc/apt/apt.conf.d/20auto-upgrades
sleep 3s;

# Validar se as configurações foram aplicadas 
apt-config dump APT::Periodic::Update-Package-Lists
apt-config dump APT::Periodic::Unattended-Upgrade
sleep 3s;

# Para e desabilita o serviço de atualização automatica
sudo systemctl stop unattended-upgrades.service ; sudo systemctl disable unattended-upgrades.service
sleep 3s;

# Valida se o serviço esta parado 
sudo systemctl status unattended-upgrades.service