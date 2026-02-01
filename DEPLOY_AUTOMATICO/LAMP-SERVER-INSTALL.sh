#!/bin/bash
set -e

apt update
apt install -y apache2
apt install -y mariadb-server mariadb-client
systemctl enable mariadb
systemctl start mariadb
apt install -y php libapache2-mod-php php-mysql php-cli php-curl php-gd php-mbstring php-xml php-zip
systemctl restart apache2
mysql_secure_installation