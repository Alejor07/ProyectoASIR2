# Decisiones de ASO para RyeNyt

## La empresa y su entorno

RyeNyt es una aplicación de calificación de música: los usuarios puntúan
y reseñan canciones y álbumes. La infraestructura del proyecto es su
**entorno de pruebas**, usado en horario de trabajo de lunes a viernes,
de 07:30 a 22:00. Fuera de ese horario se apaga para no pagar máquinas
encendidas que nadie usa.

## 3.1 Librería común

- Formato de registro único: `fecha hora [NIVEL] script: mensaje`, en
  `/var/log/ryenyt/aso.log`, para saber siempre dónde mirar.
- Gestión de errores común con `morir`, y funciones compartidas para
  cargar la configuración y exigir comandos instalados.
- Ningún script repite código que esté en la librería.

## 3.2 Copias de seguridad

- **Cada cuánto:** diaria, a las 21:30. Como máximo se pierde un día de
  reseñas y calificaciones, aceptable en el entorno de pruebas.
- **Cuántas:** se conservan 7 copias, una semana, con rotación
  automática.
- **Si se pierde el servidor:** la copia puede subirse a un bucket S3
  configurando `COPIAS_BUCKET_S3`; sin eso, las copias locales se
  pierden con la instancia.
- La contraseña de MySQL nunca va en el script ni en el repositorio:
  sale de `/etc/ryenyt/mysql.cnf` con permisos 600.
- La restauración comprueba la suma SHA256 antes de sobrescribir y se
  ha probado estropeando contenido y recuperándolo.

## 3.3 Comprobación del sistema

- El proceso web se comprueba leyendo `/proc`, la información que el
  propio sistema guarda de los procesos.
- La segunda métrica es el **uso de disco**, porque las copias y las
  subidas de usuarios lo van llenando poco a poco: aviso al 80 % y
  crítico al 90 %, umbrales cambiables en la configuración sin tocar el
  script.
- Una sola línea de salida y códigos 0, 1, 2 y 3, como piden las
  herramientas de monitorización. El script solo comprueba y avisa.

## 3.4 Apagador

- Solo detiene instancias con las etiquetas `Equipo=RyeNyt` y
  `Entorno=lab`, y la máquina que lo ejecuta, la última.
- Modo `--simular` para ver qué haría sin detener nada, y resumen con
  el ahorro estimado según el precio por hora configurado.
- Permisos mínimos del rol IAM: ver instancias y detener solo las que
  lleven las etiquetas del equipo. Sin claves en la máquina.

## 3.5 y 3.6 Cron y arranque

- Orden pensado: comprobación durante el día, copia a las 21:30 y
  apagado a las 22:00. Ver el [plan de tareas](plan_de_tareas.md).
- El user_data descarga los scripts del repositorio del equipo, instala
  la configuración, el cron y el agente de CloudWatch. La aplicación la
  configura Ansible desde Computación en la Nube; el user_data solo se
  ocupa de la administración del sistema.
- Sin secretos en el user_data: puede leerlo cualquiera con acceso a la
  consola o a la instancia.

## Fase 2

- **4.1** EventBridge Scheduler + Lambda por etiquetas para apagar a
  las 22:00 y encender a las 07:30. Gana frente al cron que no depende
  de ninguna máquina encendida, así que también enciende.
- **4.2** systemd reinicia el servidor web ante fallos, con límites de
  memoria y CPU ajustados a la instancia. Con `systemctl stop` no se
  reinicia, porque la parada es deliberada.
- **4.3** CloudWatch vigila el proceso web en los dos servidores y
  avisa al equipo si desaparece; la instancia usa rol IAM, sin claves.
- **4.4** Lista de puertos permitidos (22, 80 y 443) en el script de
  comprobación: lo que escuche fuera de la lista genera aviso y una
  persona decide, sin matar procesos automáticamente.
- **4.5** EFS solo para el contenido que cambia, las subidas de
  usuarios. El código y la configuración se despliegan igual en los dos
  servidores y no se comparten por EFS.
