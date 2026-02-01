#!/bin/bash
set -e

# Atualiza os repositorios e instala o SNMPD
sudo apt-get update
sudo apt-get install snmp snmpd -y 

# Habilita a inicialização automatica do SNMPD como Daemon
systemctl enable snmpd 

# Cria um arquivo de configuração em branco 
echo > /etc/snmp/snmpd.conf 

# Define as variaveis de comunnity e comunicação no arquivo
echo "rocommunity safeweb_snmp" | sudo tee -a /etc/snmp/snmpd.conf > /dev/null
echo "agentAddress  udp:161" | sudo tee -a /etc/snmp/snmpd.conf > /dev/null

# Reinicia o serviço e logo após valida o status
systemctl restart snmpd; systemctl status snmpd