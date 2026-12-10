#!/bin/bash
set -ex
set +x

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$REPO_DIR"
source .env

if [ "$#" -ne 1 ]; then
    echo "Uso: sudo bash scripts/restore_wordpress.sh /ruta/al/backup.tar.gz" >&2
    exit 1
fi

ARCHIVE="$(realpath "$1")"
CHECKSUM="${ARCHIVE}.sha256"

if [ ! -f "$ARCHIVE" ] || [ ! -f "$CHECKSUM" ]; then
    echo "No encuentro el backup o su archivo .sha256: $ARCHIVE" >&2
    exit 1
fi

if [ ! -f /var/www/html/wp-config.php ] || [ ! -d /var/www/html/wp-content ]; then
    echo "No parece haber una instalación WordPress en /var/www/html." >&2
    exit 1
fi

WORK_DIR="$(mktemp -d)"
trap 'rm -rf "$WORK_DIR"' EXIT

# Comparar el hash sin depender de la ruta original del archivo.
EXPECTED_HASH="$(awk 'NR == 1 {print $1}' "$CHECKSUM")"
ACTUAL_HASH="$(sha256sum "$ARCHIVE" | awk '{print $1}')"

if [ "$EXPECTED_HASH" != "$ACTUAL_HASH" ]; then
    echo "ERROR: el hash no coincide; no se restaurará el backup." >&2
    exit 1
fi
echo "Hash verificado."

# Extraer el paquete en un directorio temporal.
tar -xzf "$ARCHIVE" -C "$WORK_DIR"

for FILE in wordpress.sql wp-content.tar.gz origen.env; do
    if [ ! -f "$WORK_DIR/$FILE" ]; then
        echo "Falta $FILE dentro del paquete." >&2
        exit 1
    fi
done

# Leer solo la IP de origen; no cargar sus credenciales.
SOURCE_SERVER_NAME="$(
    grep -m1 '^SERVER_NAME=' "$WORK_DIR/origen.env" |
    cut -d= -f2- |
    tr -d "\"'"
)"

if [ -z "$SOURCE_SERVER_NAME" ]; then
    echo "No encuentro SERVER_NAME en origen.env." >&2
    exit 1
fi

if [ "$SOURCE_SERVER_NAME" = "$SERVER_NAME" ]; then
    echo "El servidor destino tiene el mismo SERVER_NAME que el origen." >&2
    echo "Detenido para evitar restaurar sobre el servidor original." >&2
    exit 1
fi

echo "Origen: $SOURCE_SERVER_NAME"
echo "Destino: $SERVER_NAME"
read -r -p 'Esto reemplazará la base de datos y wp-content del destino. Escribe RESTAURAR para continuar: ' CONFIRM
if [ "$CONFIRM" != "RESTAURAR" ]; then
    echo "Cancelado."
    exit 1
fi

# Crear copias previas del destino para poder recuperarlo.
STAMP="$(date +%Y%m%d_%H%M%S)"
ROLLBACK_DIR="/var/backups/wordpress/antes-restauracion-$STAMP"
mkdir -p "$ROLLBACK_DIR"
chmod 700 "$ROLLBACK_DIR"

mysqldump --single-transaction "$WORDPRESS_DB_NAME" \
    > "$ROLLBACK_DIR/database.sql"
tar -czf "$ROLLBACK_DIR/wp-content.tar.gz" \
    -C /var/www/html wp-content

# Preparar el wp-content restaurado antes de reemplazar el actual.
mkdir "$WORK_DIR/extract"
tar -xzf "$WORK_DIR/wp-content.tar.gz" -C "$WORK_DIR/extract"

if [ ! -d "$WORK_DIR/extract/wp-content" ]; then
    echo "El paquete no contiene el directorio wp-content esperado." >&2
    exit 1
fi

# Restaurar base de datos y contenido.
mysql -u root -e "CREATE DATABASE IF NOT EXISTS \`$WORDPRESS_DB_NAME\` CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci"
mysql -u root "$WORDPRESS_DB_NAME" < "$WORK_DIR/wordpress.sql"

rm -rf /var/www/html/wp-content
mv "$WORK_DIR/extract/wp-content" /var/www/html/wp-content

# Cambiar las referencias del IP original al IP de esta réplica.
sudo -u www-data -H wp search-replace \
    "$SOURCE_SERVER_NAME" "$SERVER_NAME" \
    --all-tables --precise --skip-columns=guid \
    --path=/var/www/html

chown -R www-data:www-data /var/www/html/wp-content
find /var/www/html/wp-content -type d -exec chmod 755 {} \;
find /var/www/html/wp-content -type f -exec chmod 644 {} \;
chmod 640 /var/www/html/wp-config.php

systemctl restart apache2

echo "Restauración terminada. Copia previa del destino: $ROLLBACK_DIR"

