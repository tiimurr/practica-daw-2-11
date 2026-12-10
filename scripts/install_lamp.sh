#!/bin/bash
set -ex
source .env

apt update
apt install -y apache2 mysql-server \
  php libapache2-mod-php php-mysql php-xml php-mbstring \
  php-curl php-zip php-gd php-intl

cp ../conf/000-default.conf /etc/apache2/sites-available/000-default.conf
a2enmod rewrite
rm -f /var/www/html/index.html

apache2ctl configtest
systemctl restart apache2
