# ASO · Administración de sistemas operativos

Proyecto intermodular de **RyeNyt**, empresa de calificación de música.
Equipo: Alejo Ruiz, Natalia Arce, Mateo Gutiérrez y Simón Jiménez.

La infraestructura que montamos es el **entorno de pruebas** de RyeNyt:
se apaga fuera del horario de trabajo (lunes a viernes, de 07:30 a
22:00) y, a la vez, tiene copias, monitorización y alta disponibilidad,
porque es ahí donde se comprueba que todo funciona antes de llevarlo a
producción.

## Fase 1 · La máquina se administra sola (diciembre)

| Apartado | Qué resuelve | Dónde está |
| --- | --- | --- |
| 3.1 Librería común | Registro y errores con el mismo formato en todos los scripts | [`fase1/lib/ryenyt_lib.sh`](fase1/lib/ryenyt_lib.sh) |
| 3.2 Copias y restauración | Copia diaria de web y base de datos, restauración probada | [`fase1/scripts/copia_seguridad.sh`](fase1/scripts/copia_seguridad.sh), [`fase1/scripts/restaurar_copia.sh`](fase1/scripts/restaurar_copia.sh) |
| 3.3 Comprobación | Proceso web según `/proc`, uso de disco y puertos, con códigos 0-3 | [`fase1/scripts/comprobar_sistema.sh`](fase1/scripts/comprobar_sistema.sh) |
| 3.4 Apagador | Detiene solo nuestras instancias por etiquetas, la propia la última, con `--simular` y ahorro estimado | [`fase1/scripts/apagador.sh`](fase1/scripts/apagador.sh) |
| 3.5 Tareas con cron | Copia, comprobación y apagado programados | [`fase1/cron/ryenyt.cron`](fase1/cron/ryenyt.cron), [plan de tareas](docs/plan_de_tareas.md) |
| 3.6 Arranque preparado | user_data que instala scripts, cron y agente de CloudWatch | [`fase1/user_data.sh`](fase1/user_data.sh) |

Configuración común, sin secretos:
[`fase1/config/ryenyt.conf.example`](fase1/config/ryenyt.conf.example).
Permisos mínimos del rol IAM del apagador:
[`fase1/config/rol-iam-apagador.json`](fase1/config/rol-iam-apagador.json).

## Fase 2 · Un servicio robusto (febrero)

| Apartado | Qué resuelve | Dónde está |
| --- | --- | --- |
| 4.1 Encender y apagar sin máquina | Lambda en Python por etiquetas, lanzada por EventBridge Scheduler | [`fase2/lambda/apagador_lambda.py`](fase2/lambda/apagador_lambda.py) |
| 4.2 Servicio que se levanta solo | systemd reinicia el servidor web y limita sus recursos | [`fase2/systemd/apache2-override.conf`](fase2/systemd/apache2-override.conf) |
| 4.3 Enterarse cuando algo falla | CloudWatch vigila el proceso web en los dos servidores y avisa | [`fase2/cloudwatch/`](fase2/cloudwatch/), [guía](docs/fase2_cloudwatch_y_eventbridge.md) |
| 4.4 Lo que no debería estar ahí | Lista de puertos permitidos en el script de comprobación | [`fase1/scripts/comprobar_sistema.sh`](fase1/scripts/comprobar_sistema.sh) |
| 4.5 Mismo contenido en los dos servidores | Amazon EFS montado de forma permanente en las subidas | [`fase2/efs/montar_efs.sh`](fase2/efs/montar_efs.sh) |

## Documentación

- [Decisiones de RyeNyt](docs/decisiones.md): horarios, copias, umbrales
  y permisos, con el porqué de cada elección.
- [Plan de tareas](docs/plan_de_tareas.md): qué se ejecuta, cuándo, con
  qué usuario, por qué en ese momento, qué pasa si falla y dónde queda
  registrado.
- [Fase 2: CloudWatch y EventBridge](docs/fase2_cloudwatch_y_eventbridge.md):
  pasos en la consola de AWS.
- [Evidencias](docs/evidencias.md): qué hay que demostrar y qué captura
  guardar de cada apartado.
- [Uso de la IA](docs/uso_de_la_ia.md): para qué se ha usado en cada
  apartado, como pide el enunciado.

## Estado actual (20 de diciembre de 2026)

- [x] Fase 1 preparada: librería común, copias y restauración,
  comprobación por `/proc`, apagador por etiquetas, cron con plan de
  tareas y user_data sin secretos.
- [x] Fase 2 preparada: Lambda por etiquetas, override de systemd,
  configuración de CloudWatch, puertos permitidos y montaje de EFS.
- [ ] Repartir los apartados entre los miembros del equipo.
- [ ] Probarlo en las instancias AWS reales: ajustar el proceso web
  (apache2 o nginx), el precio por hora del ahorro estimado y el
  bucket S3 de las copias si se usa.
- [ ] Guardar las evidencias de cada apartado en `evidencias/`, según
  la [lista de evidencias](docs/evidencias.md).

## Normas que seguimos en AWS

- Etiquetas en todo: `Entorno=lab` y `Equipo=RyeNyt`.
- Ninguna clave ni contraseña en scripts, user_data ni en este
  repositorio; las instancias trabajan con roles IAM.
- Mínimo privilegio en cada rol.
- Apagar lo que no se usa y borrar lo que ya no sirve.
