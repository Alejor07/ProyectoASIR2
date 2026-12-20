#!/usr/bin/env bash
# ============================================================
# ASO 3.2 · Restauración de una copia de seguridad de RyeNyt
#
# Uso:
#   restaurar_copia.sh [carpeta_de_la_copia]
# Sin argumentos restaura la copia más reciente.
#
# Antes de restaurar se comprueba la suma SHA256 y se pide
# confirmación, porque la restauración sobrescribe el sitio.
# La contraseña de MySQL sale del archivo de credenciales.
# ============================================================
set -uo pipefail
source "$(dirname "$0")/../lib/ryenyt_lib.sh"
cargar_config

WEB_DIR="${WEB_DIR:-/var/www/html}"
DB_NOMBRE="${DB_NOMBRE:-ryenyt}"
DB_CREDENCIALES="${DB_CREDENCIALES:-/etc/ryenyt/mysql.cnf}"
COPIAS_DIR="${COPIAS_DIR:-/var/backups/ryenyt}"

requerir_comando tar
requerir_comando mysql
requerir_comando sha256sum

ORIGEN="${1:-$(ls -1d "$COPIAS_DIR"/ryenyt-* 2>/dev/null | sort -r | head -n 1)}"
[[ -n "$ORIGEN" && -d "$ORIGEN" ]] || morir "No se encontró la copia a restaurar"
[[ -r "$DB_CREDENCIALES" ]] || morir "No se puede leer el archivo de credenciales: $DB_CREDENCIALES"

log_info "Copia elegida para restaurar: $ORIGEN"

# 1. Comprobar que la copia no está dañada
if [[ -f "$ORIGEN/SHA256SUMS" ]]; then
    (cd "$ORIGEN" && sha256sum -c SHA256SUMS >/dev/null) \
        || morir "La suma de comprobación no coincide: la copia está dañada"
    log_info "Suma de comprobación correcta"
fi

# 2. Confirmación, salvo que se pase --si (para pruebas guiadas)
if [[ "${2:-}" != "--si" ]]; then
    read -r -p "Se sobrescribirán $WEB_DIR y la base de datos $DB_NOMBRE. ¿Seguir? [s/N] " respuesta
    [[ "$respuesta" =~ ^[sS]$ ]] || morir "Restauración cancelada por el usuario"
fi

# 3. Restaurar los archivos web
asegurar_directorio "$(dirname "$WEB_DIR")"
tar -xzf "$ORIGEN/web.tar.gz" -C "$(dirname "$WEB_DIR")" \
    || morir "Falló la restauración de los archivos web"
log_info "Archivos web restaurados en $WEB_DIR"

# 4. Restaurar la base de datos
gzip -dc "$ORIGEN/base_de_datos.sql.gz" \
    | mysql --defaults-extra-file="$DB_CREDENCIALES" "$DB_NOMBRE" \
    || morir "Falló la restauración de la base de datos"
log_info "Base de datos $DB_NOMBRE restaurada"

log_info "Restauración terminada desde $ORIGEN"
