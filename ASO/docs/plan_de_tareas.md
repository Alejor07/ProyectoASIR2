# Plan de tareas programadas de ryenyt (ASO 3.5)

Horario de trabajo del entorno de pruebas: **lunes a viernes de 07:30 a
22:00**. Fuera de ese horario el entorno está apagado para no pagar por
lo que no se usa.

| Tarea | Qué se ejecuta | Cuándo | Usuario | Por qué en ese momento | Si falla | Registro |
| --- | --- | --- | --- | --- | --- | --- |
| Comprobación | `comprobar_sistema.sh` | Cada 5 minutos, de 07:00 a 21:55, de lunes a viernes | root | Detectar la caída del servidor web o un disco lleno antes que los usuarios, durante todo el horario de trabajo | El script devuelve código 1, 2 o 3 y la línea queda en el registro; no toca procesos | `/var/log/ryenyt/comprobaciones.log` |
| Copia de seguridad | `copia_seguridad.sh` | 21:30, de lunes a viernes | root | Al final de la jornada, para guardar el trabajo del día, y **antes** del apagado: una copia programada después del apagado no se haría nunca | Queda registrado el error con la librería común; la copia anterior sigue disponible | `/var/log/ryenyt/aso.log` |
| Apagado | `apagador.sh` | 22:00, de lunes a viernes | root | Fin del horario de trabajo; detiene solo las instancias del equipo por etiquetas y la propia la última | Queda registrado qué instancias no se pudieron detener | `/var/log/ryenyt/aso.log` |

En la **fase 2**, el apagado y el encendido (07:30) pasan a EventBridge
Scheduler + Lambda, porque una tarea dentro de una máquina depende de
que esa máquina esté encendida y el apagador de cron no puede encender
el entorno por la mañana. La copia y la comprobación siguen en cron
dentro de cada servidor.

## Avisos de cron

- cron ejecuta con un entorno mínimo: por eso el archivo de cron fija
  `SHELL` y `PATH` y todas las rutas son absolutas.
- Las tareas se han probado en cron, no solo a mano, y dejan rastro en
  el registro también cuando fallan.
- El archivo se instala como `/etc/cron.d/ryenyt` desde el user_data,
  así una instancia nueva nace con la planificación hecha.
