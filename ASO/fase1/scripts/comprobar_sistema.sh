#!/usr/bin/env bash
# ============================================================
# ASO 3.3 y 4.4 · Comprobación del sistema de ryenyt
#
# Sigue la convención de las herramientas de monitorización:
# escribe UNA sola línea con el resultado y termina con un
# código de salida: 0 correcto, 1 aviso, 2 crítico, 3 desconocido.
#
# Comprueba:
#   1. Que el proceso del servidor web está vivo, leyendo la
#      información que el sistema guarda en /proc.
#   2. El uso de disco, con umbrales configurables sin tocar
#      el script (config/ryenyt.conf).
#   3. Que no hay puertos en escucha fuera de la lista de lo
#      permitido (apartado 4.4).
#
# Este script SOLO comprueba y avisa: no mata ni toca procesos.
# ============================================================
set -uo pipefail
source "$(dirname "$0")/../lib/ryenyt_lib.sh"
cargar_config

PROCESO_WEB="${PROCESO_WEB:-apache2}"
DISCO_AVISO="${DISCO_AVISO:-80}"
DISCO_CRITICO="${DISCO_CRITICO:-90}"
PUERTOS_PERMITIDOS="${PUERTOS_PERMITIDOS:-}"

estado=0
mensajes=()

# --- 1. Proceso web vivo, según /proc ---
# Cada proceso tiene su carpeta /proc/<pid> y dentro el archivo
# comm con su nombre. Si ninguna coincide, el servicio está caído.
pids_web=()
for comm in /proc/[0-9]*/comm; do
    [[ -r "$comm" ]] || continue
    if [[ "$(cat "$comm" 2>/dev/null)" == "$PROCESO_WEB" ]]; then
        pids_web+=("$(basename "$(dirname "$comm")")")
    fi
done

if (( ${#pids_web[@]} > 0 )); then
    mensajes+=("web $PROCESO_WEB activa (${#pids_web[@]} procesos)")
else
    mensajes+=("CRÍTICO: el proceso web $PROCESO_WEB no está en /proc")
    estado=2
fi

# --- 2. Uso de disco ---
uso_disco="$(df -P / | awk 'NR==2 {gsub("%","",$5); print $5}')"
if [[ "$uso_disco" =~ ^[0-9]+$ ]]; then
    if (( uso_disco >= DISCO_CRITICO )); then
        mensajes+=("CRÍTICO: disco al ${uso_disco}% (umbral ${DISCO_CRITICO}%)")
        estado=2
    elif (( uso_disco >= DISCO_AVISO )); then
        mensajes+=("AVISO: disco al ${uso_disco}% (umbral ${DISCO_AVISO}%)")
        (( estado < 1 )) && estado=1
    else
        mensajes+=("disco al ${uso_disco}%")
    fi
else
    mensajes+=("DESCONOCIDO: no se pudo leer el uso de disco")
    (( estado < 3 )) && estado=3
fi

# --- 3. Puertos en escucha fuera de lo permitido (4.4) ---
if [[ -n "$PUERTOS_PERMITIDOS" ]] && command -v ss >/dev/null 2>&1; then
    no_permitidos=()
    while read -r puerto; do
        [[ -n "$puerto" ]] || continue
        permitido=0
        for p in $PUERTOS_PERMITIDOS; do
            [[ "$puerto" == "$p" ]] && permitido=1
        done
        (( permitido == 0 )) && no_permitidos+=("$puerto")
    done < <(ss -tlnH | awk '{print $4}' | sed 's/.*://' | sort -un)

    if (( ${#no_permitidos[@]} > 0 )); then
        mensajes+=("CRÍTICO: puertos en escucha no permitidos: ${no_permitidos[*]}")
        estado=2
    else
        mensajes+=("puertos en escucha dentro de lo permitido")
    fi
fi

# Una sola línea de salida, como piden las herramientas de monitorización.
salida="${mensajes[0]}"
for mensaje in "${mensajes[@]:1}"; do
    salida="$salida; $mensaje"
done
printf '%s\n' "$salida"
exit "$estado"
