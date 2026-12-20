#!/usr/bin/env bash
# ============================================================
# ASO 3.4 · Apagador del entorno de pruebas de ryenyt
#
# Detiene SOLO las instancias del equipo, identificadas por
# etiquetas, y la máquina en la que se ejecuta la última.
# Trabaja con el rol IAM de la instancia: no hay claves
# guardadas en la máquina.
#
# Uso:
#   apagador.sh            Detiene las instancias.
#   apagador.sh --simular  Muestra qué haría, sin detener nada.
# ============================================================
set -uo pipefail
source "$(dirname "$0")/../lib/ryenyt_lib.sh"
cargar_config

ETIQUETA_EQUIPO="${ETIQUETA_EQUIPO:-ryenyt}"
ETIQUETA_ENTORNO="${ETIQUETA_ENTORNO:-lab}"
PRECIO_HORA_EUR="${PRECIO_HORA_EUR:-0.02}"
HORAS_APAGADO="${HORAS_APAGADO:-9.5}"

SIMULAR=0
[[ "${1:-}" == "--simular" ]] && SIMULAR=1

requerir_comando aws
requerir_comando curl

# --- Identidad y región de esta instancia, vía metadatos (IMDSv2) ---
TOKEN="$(curl -s -X PUT "http://169.254.169.254/latest/api/token" \
    -H "X-aws-ec2-metadata-token-ttl-seconds: 60")" \
    || morir "No se pudo obtener el token de metadatos"
MI_ID="$(curl -s -H "X-aws-ec2-metadata-token: $TOKEN" \
    http://169.254.169.254/latest/meta-data/instance-id)"
REGION="$(curl -s -H "X-aws-ec2-metadata-token: $TOKEN" \
    http://169.254.169.254/latest/meta-data/placement/region)"
[[ -n "$MI_ID" && -n "$REGION" ]] || morir "No se pudo identificar esta instancia"
log_info "Esta instancia es $MI_ID en la región $REGION"

# --- Solo nuestras instancias en ejecución, por etiquetas ---
mapfile -t INSTANCIAS < <(aws ec2 describe-instances \
    --region "$REGION" \
    --filters \
        "Name=tag:Equipo,Values=$ETIQUETA_EQUIPO" \
        "Name=tag:Entorno,Values=$ETIQUETA_ENTORNO" \
        "Name=instance-state-name,Values=running" \
    --query "Reservations[].Instances[].InstanceId" \
    --output text | tr '\t' '\n')

(( ${#INSTANCIAS[@]} > 0 )) || morir "No se encontraron instancias del equipo en ejecución"

# La nuestra se detiene la última, para que el script termine su trabajo.
ORDENADAS=()
for id in "${INSTANCIAS[@]}"; do
    [[ "$id" != "$MI_ID" ]] && ORDENADAS+=("$id")
done
ORDENADAS+=("$MI_ID")

log_info "Instancias a detener, en orden: ${ORDENADAS[*]}"

detenidas=0
for id in "${ORDENADAS[@]}"; do
    if (( SIMULAR )); then
        log_info "[SIMULACIÓN] Se detendría $id"
    else
        if aws ec2 stop-instances --region "$REGION" --instance-ids "$id" >/dev/null; then
            log_info "Detenida $id"
        else
            log_error "No se pudo detener $id"
            continue
        fi
    fi
    detenidas=$((detenidas + 1))
done

# --- Resumen con el ahorro estimado ---
ahorro="$(awk -v n="$detenidas" -v p="$PRECIO_HORA_EUR" -v h="$HORAS_APAGADO" \
    'BEGIN { printf "%.2f", n * p * h }')"
if (( SIMULAR )); then
    log_info "Resumen (simulación): se detendrían $detenidas instancias; ahorro estimado esta noche: ${ahorro} EUR"
else
    log_info "Resumen: $detenidas instancias detenidas; ahorro estimado esta noche: ${ahorro} EUR"
fi
