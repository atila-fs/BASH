#!/bin/bash

set -e

echo "[1/6] PARANDO SERVIÇOS RELACIONADOS..."
systemctl stop apache2 || true
systemctl stop php*-fpm || true

echo "[2/6] REMOVENDO PHP E COMPOSER..."
apt-get purge -y 'php*' composer
apt-get autoremove -y
apt-get autoclean -y

echo "[3/6] REMOVENDO DIRETÓRIOS DO PHP E COMPOSER..."
rm -rf /etc/php /var/lib/php /root/.composer /usr/local/bin/composer

echo "[4/6] REMOVENDO BOOKSTACK..."
rm -rf /var/www/html/bookstack /opt/bookstack

echo "[5/6] REMOVENDO POSSÍVEIS CONFIGS DO NGINX/Apache RELACIONADOS..."
rm -f /etc/apache2/sites-enabled/bookstack.conf
rm -f /etc/apache2/sites-available/bookstack.conf

echo "[6/6] LIMPEZA CONCLUÍDA."