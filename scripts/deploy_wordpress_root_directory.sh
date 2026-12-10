#!/bin/bash
set -ex
source .env

# Descargar y extraer WordPress en /tmp
cd /tmp
curl -fL https://wordpress.org/latest.tar.gz -o wordpress.tar.gz
tar -xzf wordpress.tar.gz

# Copiar sin mover ni eliminar archivos existentes
cp -a /tmp/wordpress/. /var/www/html/

# Crear base de datos y usuario
mysql -u root <<< "CREATE DATABASE IF NOT EXISTS $WORDPRESS_DB_NAME CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci"
mysql -u root <<< "CREATE USER IF NOT EXISTS '$WORDPRESS_DB_USER'@'$IP_CLIENTE_MYSQL' IDENTIFIED BY '$WORDPRESS_DB_PASSWORD'"
mysql -u root <<< "GRANT ALL PRIVILEGES ON $WORDPRESS_DB_NAME.* TO '$WORDPRESS_DB_USER'@'$IP_CLIENTE_MYSQL'"

# Crear wp-config.php solo si todavía no existe
if [ ! -f /var/www/html/wp-config.php ]; then
    cp /var/www/html/wp-config-sample.php /var/www/html/wp-config.php
fi

# Configurar la conexión a la base de datos
sed -i "s/database_name_here/$WORDPRESS_DB_NAME/" /var/www/html/wp-config.php
sed -i "s/username_here/$WORDPRESS_DB_USER/" /var/www/html/wp-config.php
sed -i "s/password_here/$WORDPRESS_DB_PASSWORD/" /var/www/html/wp-config.php
sed -i "s/localhost/$WORDPRESS_DB_HOST/" /var/www/html/wp-config.php

# Copiar las reglas y sustituir IP_ADMIN_HERE
sed "s/IP_ADMIN_HERE/$IP_ADMIN/g" ../htaccess/.htaccess > /var/www/html/.htaccess
mkdir -p /var/www/html/wp-admin
sed "s/IP_ADMIN_HERE/$IP_ADMIN/g" ../htaccess/wp-admin.htaccess \
    > /var/www/html/wp-admin/.htaccess

# Asignar propietario y permisos
chown -R www-data:www-data /var/www/html
find /var/www/html -type d -exec chmod 755 {} \;
find /var/www/html -type f -exec chmod 644 {} \;
chmod 640 /var/www/html/wp-config.php

# Reiniciar Apache
systemctl restart apache2

