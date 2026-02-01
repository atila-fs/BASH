#!/bin/bash
set -euo pipefail

export DEBIAN_FRONTEND=noninteractive
export COMPOSER_ALLOW_SUPERUSER=1

echo "Atualizando pacotes e instalando utilitários..."
apt update && apt -y upgrade
apt install -y curl wget unzip git gnupg2 software-properties-common lsb-release ca-certificates apt-transport-https ufw

DISTRO_ID=$( . /etc/os-release && echo "$ID" )

# PHP
echo "Instalando PHP 8.4..."
if [[ "$DISTRO_ID" == "ubuntu" ]]; then
  add-apt-repository -y ppa:ondrej/php
  apt update
elif [[ "$DISTRO_ID" == "debian" ]]; then
  echo "deb https://packages.sury.org/php/ $(lsb_release -sc) main" > /etc/apt/sources.list.d/php-sury.list
  wget -qO- https://packages.sury.org/php/apt.gpg | gpg --dearmor -o /etc/apt/trusted.gpg.d/php-sury.gpg
  apt update
fi

apt install -y \
  php8.4 php8.4-cli php8.4-common php8.4-mbstring php8.4-xml php8.4-curl php8.4-zip php8.4-bcmath php8.4-gd \
  php8.4-intl php8.4-fpm

# PHP Redis
# apt install -y php8.4-redis

# PHP Composer
echo "Instalando Composer..."
if ! command -v composer >/dev/null 2>&1; then
  curl -sS https://getcomposer.org/installer | php
  mv composer.phar /usr/local/bin/composer
  chmod +x /usr/local/bin/composer
fi
composer --version

# Laravel
echo "Instalando Laravel 12.x..."
APP_DIR=/opt/laravel-app
if [ ! -d "$APP_DIR" ]; then
  composer create-project laravel/laravel:^12.0 "$APP_DIR" --no-interaction --prefer-dist --no-progress
fi

cd "$APP_DIR"

composer require laravel/framework:12.16.* --update-with-all-dependencies --no-interaction --no-progress || {
  echo "Aviso: não foi possível travar em 12.16.*. Mantendo 12.x instalado."
}

[ -f .env ] || cp .env.example .env
php artisan key:generate --force

chown -R www-data:www-data storage bootstrap/cache
chmod -R 775 storage bootstrap/cache

# Validação do ambiente
echo "Validando ambiente configurado..."
php -v | head -n1 | grep -q "PHP 8.4" && echo "✅ PHP 8.4 ok" || echo "❌ PHP 8.4 não encontrado"
command -v composer >/dev/null 2>&1 && echo "✅ Composer ok" || echo "❌ Composer não encontrado"
[ -f "$APP_DIR/artisan" ] && echo "✅ Laravel encontrado em $APP_DIR" || echo "❌ Laravel não encontrado em $APP_DIR"
php artisan --version || true