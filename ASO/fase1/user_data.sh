#!/usr/bin/env bash
# ============================================================
# ASO 3.6 · Script de arranque (user_data) de ryenyt
#
# Una instancia nueva queda preparada sin que nadie entre en
# ella: scripts y librería instalados, configuración, tareas
# programadas y agente de CloudWatch instalado para la fase 2.
#
# La aplicación se configura con Ansible desde Computación en
# la Nube; este user_data solo se ocupa de la administración
# del sistema, para no configurar lo mismo desde dos sitios.
#
# SIN SECRETOS: el user_data puede leerlo cualquiera con
# acceso a la consola o a la instancia. Nada de contraseñas,
# claves ni tokens. Las credenciales de MySQL se crean a mano
# en /etc/ryenyt/mysql.cnf con permisos 600, y AWS se usa con
# el rol IAM de la instancia.
# ============================================================
set -euo pipefail
exec > /var/log/ryenyt-user-data.log 2>&1
echo "=== user_data de ryenyt: $(date '+%Y-%m-%d %H:%M:%S') ==="

export DEBIAN_FRONTEND=noninteractive
apt-get update -y
apt-get install -y curl tar gzip awscli mysql-client

# --- Descargar los scripts desde el repositorio del equipo ---
mkdir -p /opt/ryenyt-aso /etc/ryenyt /var/log/ryenyt /var/backups/ryenyt
curl -fsSL "https://github.com/Alejor07/ProyectoASIR2/archive/refs/heads/main.tar.gz" \
    -o /tmp/proyectoasir2.tar.gz
tar -xzf /tmp/proyectoasir2.tar.gz -C /tmp
cp -r /tmp/ProyectoASIR2-main/ASO/fase1 /opt/ryenyt-aso/
cp -r /tmp/ProyectoASIR2-main/ASO/fase2 /opt/ryenyt-aso/ || true
chmod +x /opt/ryenyt-aso/fase1/scripts/*.sh

# --- Configuración común (sin secretos) ---
if [[ ! -f /etc/ryenyt/ryenyt.conf ]]; then
    cp /opt/ryenyt-aso/fase1/config/ryenyt.conf.example /etc/ryenyt/ryenyt.conf
fi

# --- Tareas programadas ---
cp /opt/ryenyt-aso/fase1/cron/ryenyt.cron /etc/cron.d/ryenyt
chmod 644 /etc/cron.d/ryenyt
systemctl enable --now cron || systemctl enable --now crond || true

# --- Agente de CloudWatch, para la fase 2 ---
curl -fsSL "https://s3.amazonaws.com/amazoncloudwatch-agent/ubuntu/amd64/latest/amazon-cloudwatch-agent.deb" \
    -o /tmp/amazon-cloudwatch-agent.deb
dpkg -i /tmp/amazon-cloudwatch-agent.deb || apt-get install -f -y

echo "=== user_data terminado: scripts, cron y agente instalados ==="
