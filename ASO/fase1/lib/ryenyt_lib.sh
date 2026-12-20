#!/usr/bin/env bash
# ============================================================
# ASO 3.1 · Librería común de scripts de ryenyt
#
# Todos los scripts del equipo cargan esta librería para:
#   - registrar mensajes con el mismo formato y en el mismo sitio
#   - gestionar errores de la misma manera
#   - cargar la configuración común sin repetir código
#
# Uso en cada script:
#   source "$(dirname "$0")/../lib/ryenyt_lib.sh"
#   cargar_config
# ============================================================

# Formato de registro: fecha y hora, nivel, script y mensaje.
# Ejemplo: 2026-12-20 21:30:01 [INFO] copia_seguridad.sh: Copia creada
RYENYT_LOG_DIR="${RYENYT_LOG_DIR:-/var/log/ryenyt}"
RYENYT_LOG_FILE="${RYENYT_LOG_FILE:-$RYENYT_LOG_DIR/aso.log}"
RYENYT_SCRIPT="$(basename "$0")"

registrar() {
    local nivel="$1"; shift
    local linea
    linea="$(date '+%Y-%m-%d %H:%M:%S') [$nivel] $RYENYT_SCRIPT: $*"
    echo "$linea"
    # Si el directorio de registro existe o se puede crear, se guarda
    # también en el archivo común. Si no, no se rompe el script.
    if mkdir -p "$RYENYT_LOG_DIR" 2>/dev/null; then
        echo "$linea" >> "$RYENYT_LOG_FILE" 2>/dev/null || true
    fi
}

log_info()  { registrar "INFO"  "$@"; }
log_aviso() { registrar "AVISO" "$@"; }
log_error() { registrar "ERROR" "$@" >&2; }

# Gestión común de errores: registra y termina con código 1.
morir() {
    log_error "$*"
    exit 1
}

# Comprueba que un comando necesario está instalado.
requerir_comando() {
    command -v "$1" >/dev/null 2>&1 || morir "Falta el comando necesario: $1"
}

# Carga la configuración común. Busca, en este orden:
#   1. La variable RYENYT_CONFIG, si está definida.
#   2. /etc/ryenyt/ryenyt.conf (instalación en el servidor).
#   3. config/ryenyt.conf junto a los scripts (pruebas).
# La configuración nunca contiene contraseñas ni claves.
cargar_config() {
    local candidata
    for candidata in \
        "${RYENYT_CONFIG:-}" \
        "/etc/ryenyt/ryenyt.conf" \
        "$(dirname "$0")/../config/ryenyt.conf"
    do
        if [[ -n "$candidata" && -r "$candidata" ]]; then
            # shellcheck disable=SC1090
            source "$candidata"
            return 0
        fi
    done
    log_aviso "No se encontró archivo de configuración; se usan los valores por defecto"
}

# Crea un directorio si no existe, o termina con error claro.
asegurar_directorio() {
    mkdir -p "$1" 2>/dev/null || morir "No se puede crear el directorio: $1"
}
