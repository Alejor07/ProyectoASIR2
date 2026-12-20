# Fase 2 en la consola de AWS: EventBridge y CloudWatch

Estos apartados se configuran en AWS; aquí quedan los pasos y las
decisiones para poder repetirlos y explicarlos.

## 4.1 Encendido y apagado con EventBridge Scheduler + Lambda

1. Crear la función Lambda `ryenyt-apagador` en Python con el código de
   [`../fase2/lambda/apagador_lambda.py`](../fase2/lambda/apagador_lambda.py).
2. Rol IAM de la función, con permisos mínimos: `ec2:DescribeInstances`
   y `ec2:StartInstances` / `ec2:StopInstances` solo sobre instancias
   con las etiquetas `Equipo=ryenyt` y `Entorno=lab`. Sin claves.
3. En EventBridge Scheduler, dos programaciones de lunes a viernes:
   - 22:00, entrada `{"accion": "apagar"}`.
   - 07:30, entrada `{"accion": "encender"}`.
4. Al activar esto se retira la línea del apagador de cron de la fase 1,
   para que no haya dos sistemas apagando a la vez. La copia de las
   21:30 sigue en cron, antes del apagado.

Qué gana frente al cron, en dos líneas: no depende de ninguna máquina
encendida, así que también puede encender el entorno por la mañana; y
localiza las instancias por etiquetas, no por identificadores fijos.

## 4.3 Vigilancia con CloudWatch

1. El agente de CloudWatch ya queda instalado desde el user_data de la
   fase 1. Se configura con
   [`../fase2/cloudwatch/agente-cloudwatch.json`](../fase2/cloudwatch/agente-cloudwatch.json),
   que publica en el espacio de nombres `ryenyt` el número de procesos
   del servidor web y el uso de disco de cada servidor.
2. La instancia trabaja con un rol IAM con permiso para publicar
   métricas (`CloudWatchAgentServerPolicy`), sin claves.
3. Alarma por servidor: si `pid_count` del proceso web es 0 durante dos
   periodos seguidos de un minuto, la alarma salta y avisa al equipo
   por correo mediante SNS.
4. Comprobación: parar el servidor web, recibir el aviso y ver cómo la
   alarma vuelve a su estado normal al arrancarlo de nuevo.

La vigilancia está fuera de la máquina vigilada: si el servidor entero
cae, CloudWatch deja de recibir métricas y la alarma también salta.

## 4.5 EFS, recordatorio de red

- Crear el sistema de archivos EFS con destinos de montaje en las
  subredes de los dos servidores web.
- Su grupo de seguridad solo permite el puerto 2049 (NFS) desde el
  grupo de seguridad de los servidores web, nada más.
- En cada servidor, ejecutar
  [`../fase2/efs/montar_efs.sh`](../fase2/efs/montar_efs.sh) con el
  identificador del EFS; deja el montaje permanente en `/etc/fstab`.
