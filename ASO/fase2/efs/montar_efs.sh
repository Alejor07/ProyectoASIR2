#!/usr/bin/env bash
# ============================================================
# ASO 4.5 · Contenido compartido entre los dos servidores web
#
# Monta el sistema de archivos Amazon EFS de forma permanente
# en la carpeta de contenido que cambia (subidas de usuarios:
# imágenes de reseñas y avatares), para que lo que se sube en
# un servidor se vea en el otro.
#
# Uso: montar_efs.sh fs-0123456789abcdef0
#   El identificador del EFS se pasa como argumento; no es un
#   secreto. El acceso de red se ajusta en AWS: el grupo de
#   seguridad del EFS solo permite el puerto 2049 (NFS) desde
#   el grupo de seguridad de los servidores web.
#
# Qué se comparte y qué no:
#   - SÍ: /var/www/html/subidas (contenido que cambia).
#   - NO: el código de la web ni la configuración, que se
#     despliegan igual en los dos servidores con Ansible.
# ============================================================
set -uo pipefail
source "$(dirname "$0")/../../fase1/lib/ryenyt_lib.sh"
cargar_config

EFS_ID="${1:-}"
[[ -n "$EFS_ID" ]] || morir "Uso: montar_efs.sh <id-del-efs>"
PUNTO_MONTAJE="${EFS_PUNTO_MONTAJE:-/var/www/html/subidas}"

requerir_comando mount
asegurar_directorio "$PUNTO_MONTAJE"

# Cliente NFS si no está instalado.
if ! command -v mount.nfs4 >/dev/null 2>&1; then
    log_info "Instalando el cliente NFS"
    apt-get update -y && apt-get install -y nfs-common \
        || morir "No se pudo instalar nfs-common"
fi

# Región desde los metadatos de la instancia (IMDSv2).
TOKEN="$(curl -s -X PUT "http://169.254.169.254/latest/api/token" \
    -H "X-aws-ec2-metadata-token-ttl-seconds: 60")"
REGION="$(curl -s -H "X-aws-ec2-metadata-token: $TOKEN" \
    http://169.254.169.254/latest/meta-data/placement/region)"
[[ -n "$REGION" ]] || morir "No se pudo obtener la región de la instancia"

ORIGEN="$EFS_ID.efs.$REGION.amazonaws.com:/"
OPCIONES="nfsvers=4.1,rsize=1048576,wsize=1048576,hard,timeo=600,retrans=2,noresvport,_netdev"

# Montaje permanente en /etc/fstab, para que tras un reinicio
# todo se vuelva a montar solo.
if ! grep -q "$EFS_ID" /etc/fstab; then
    echo "$ORIGEN $PUNTO_MONTAJE nfs4 $OPCIONES 0 0" >> /etc/fstab
    log_info "Entrada añadida a /etc/fstab"
fi

mount "$PUNTO_MONTAJE" || morir "Falló el montaje de $ORIGEN en $PUNTO_MONTAJE"
log_info "EFS $EFS_ID montado en $PUNTO_MONTAJE"
df -h "$PUNTO_MONTAJE"
