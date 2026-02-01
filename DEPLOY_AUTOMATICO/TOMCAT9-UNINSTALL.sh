#!/bin/bash
set -e

# Parar o serviço Tomcat
echo "Parando o serviço Tomcat..."
sudo systemctl stop tomcat9

# Desabilitar o serviço Tomcat
echo "Desabilitando o serviço Tomcat..."
sudo systemctl disable tomcat9

# Remover o serviço Tomcat
echo "Removendo o serviço Tomcat..."
sudo rm /etc/systemd/system/tomcat9.service

# Remover o usuário do Tomcat
echo "Removendo o usuário Tomcat..."
sudo userdel tomcat

# Remover o grupo do Tomcat
echo "Removendo o grupo do Tomcat..."
sudo groupdel tomcat

# Remover o diretório do Tomcat
echo "Removendo o diretório do Tomcat..."
sudo rm -rf /opt/tomcat

# Limpar o link simbólico para a pasta Webapps
echo "Limpando o link simbólico para a pasta Webapps..."
home_dir=$HOME
rm -f $home_dir/webapps

echo "Desinstalação concluída com sucesso."