#!/usr/bin/env bash
# ============================================================
# ASO 3.2 · Copia de seguridad del sitio web de RyeNyt
#
# Copia los archivos web y la base de datos, con fecha en el
# nombre, suma de comprobación y rotación de copias antiguas.
# La contraseña de MySQL NO está en este script: se lee del
# archivo de credenciales con permisos 600.
#
# Decisiones de RyeNyt:
#   - Copia diaria: como máximo se pierde un día de reseñas y
#     calificaciones, aceptable para el entorno de pruebas.
#   - Se conservan 7 copias (una semana).
#   - Si se configura un bucket S3, cada copia se sube también
#     fuera del servidor, por si se pierde la instancia.
# ============================================================
set -uo pipefail
source "$(dirname "$0")/../lib/ryenyt_lib.sh"
cargar_config

WEB_DIR="${WEB_DIR:-/var/www/html}"
DB_NOMBRE="${DB_NOMBRE:-ryenyt}"
DB_CREDENCIALES="${DB_CREDENCIALES:-/etc/ryenyt/mysql.cnf}"
COPIAS_DIR="${COPIAS_DIR:-/var/backups/ryenyt}"
COPIAS_CONSERVAR="${COPIAS_CONSERVAR:-7}"
COPIAS_BUCKET_S3="${COPIAS_BUCKET_S3:-}"

requerir_comando tar
requerir_comando mysqldump
requerir_comando sha256sum
[[ -d "$WEB_DIR" ]] || morir "No existe la carpeta web: $WEB_DIR"
[[ -r "$DB_CREDENCIALES" ]] || morir "No se puede leer el archivo de credenciales: $DB_CREDENCIALES"
asegurar_directorio "$COPIAS_DIR"

FECHA="$(date '+%Y%m%d-%H%M%S')"
DESTINO="$COPIAS_DIR/ryenyt-$FECHA"
mkdir -p "$DESTINO" || morir "No se puede crear $DESTINO"

log_info "Iniciando copia de seguridad en $DESTINO"

# 1. Archivos del sitio web
if tar -czf "$DESTINO/web.tar.gz" -C "$(dirname "$WEB_DIR")" "$(basename "$WEB_DIR")"; then
    log_info "Archivos web copiados desde $WEB_DIR"
else
    morir "Falló la copia de los archivos web"
fi

# 2. Base de datos (la contraseña sale del archivo de credenciales)
if mysqldump --defaults-extra-file="$DB_CREDENCIALES" \
        --single-transaction --routines "$DB_NOMBRE" \
        | gzip > "$DESTINO/base_de_datos.sql.gz"; then
    log_info "Base de datos $DB_NOMBRE copiada"
else
    morir "Falló la copia de la base de datos"
fi

# 3. Suma de comprobación para detectar copias dañadas
(cd "$DESTINO" && sha256sum web.tar.gz base_de_datos.sql.gz > SHA256SUMS) \
    || morir "Falló la suma de comprobación"

# 4. Subida opcional a S3, fuera del servidor
if [[ -n "$COPIAS_BUCKET_S3" ]]; then
    requerir_comando aws
    if aws s3 sync "$DESTINO" "s3://$COPIAS_BUCKET_S3/ryenyt-$FECHA/" --only-show-errors; then
        log_info "Copia subida a s3://$COPIAS_BUCKET_S3/ryenyt-$FECHA/"
    else
        morir "La copia local está hecha, pero falló la subida a S3"
    fi
fi

# 5. Rotación: se conservan las copias más recientes
mapfile -t COPIAS < <(ls -1d "$COPIAS_DIR"/ryenyt-* 2>/dev/null | sort -r)
if (( ${#COPIAS[@]} > COPIAS_CONSERVAR )); then
    for antigua in "${COPIAS[@]:COPIAS_CONSERVAR}"; do
        rm -rf "$antigua"
        log_info "Copia antigua eliminada: $antigua"
    done
fi

log_info "Copia de seguridad terminada: $DESTINO"
