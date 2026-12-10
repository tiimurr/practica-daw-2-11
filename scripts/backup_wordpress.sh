#!/bin/bash
set -ex
set +x

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$REPO_DIR"
source .env

WORK_DIR="$(mktemp -d)"
TIMESTAMP="$(date +%Y%m%d_%H%M%S)"
BACKUP="/tmp/wordpress-backup-${TIMESTAMP}.tar.gz"

cleanup() {
    rm -rf "$WORK_DIR"
}
trap cleanup EXIT

# Exportar la base de datos
mysqldump --single-transaction --routines --triggers \
    "$WORDPRESS_DB_NAME" > "$WORK_DIR/wordpress.sql"

# Empaquetar wp-content
tar -czf "$WORK_DIR/wp-content.tar.gz" \
    -C /var/www/html wp-content

# Guardar la configuración de origen requerida para la restauración
cp "$REPO_DIR/.env" "$WORK_DIR/origen.env"

# Crear el paquete y su hash
tar -czf "$BACKUP" -C "$WORK_DIR" \
    wordpress.sql wp-content.tar.gz origen.env

sha256sum "$BACKUP" > "${BACKUP}.sha256"
chmod 600 "$BACKUP" "${BACKUP}.sha256"

echo "Backup creado: $BACKUP"
echo "Hash creado: ${BACKUP}.sha256"

