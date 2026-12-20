# Evidencias de ASO: qué demostrar y qué guardar

Guardar las capturas en [`../evidencias/`](../evidencias/) con nombres
como `3.2_restauracion.png`. Cada apartado se demuestra funcionando,
delante del profesorado cuando lo pida.

## Fase 1

- **3.1 Librería común:** los scripts cargan `ryenyt_lib.sh` y el
  registro `/var/log/ryenyt/aso.log` muestra mensajes de varios scripts
  con el mismo formato.
- **3.2 Copias:** estropear contenido del sitio y recuperarlo con la
  copia; captura de la carpeta de copias con fechas y de la
  restauración terminada.
- **3.3 Comprobación:** parar el servidor web y ver el resultado
  crítico con código de salida 2 (`echo $?`); arrancarlo y ver el
  correcto con código 0.
- **3.4 Apagador:** primero `--simular` y luego de verdad; captura del
  resumen con el ahorro y de las instancias detenidas en la consola,
  en el orden correcto.
- **3.5 Cron:** las tareas se ejecutan solas a su hora y dejan rastro en
  el registro, también cuando fallan; captura del registro con las
  horas de ejecución.
- **3.6 user_data:** lanzar una instancia nueva con el user_data y, sin
  tocarla, comprobar que están los scripts, el cron y el agente.

## Fase 2

- **4.1 EventBridge + Lambda:** las instancias se apagan y se encienden
  solas a la hora prevista; captura de los registros de la función con
  las instancias que ha tocado.
- **4.2 systemd:** terminar a mano el proceso del servidor web y ver
  cómo vuelve solo; saber explicar por qué con `systemctl stop` no
  ocurre.
- **4.3 CloudWatch:** parar el servidor web, recibir el aviso y ver la
  alarma volver a su estado normal.
- **4.4 Lista de lo permitido:** abrir un puerto no permitido, por
  ejemplo con `nc -l 9999`, y ver el aviso de la comprobación.
- **4.5 EFS:** subir un archivo en un servidor y verlo en el otro; el
  sitio sigue funcionando con un servidor caído y tras un reinicio el
  montaje vuelve solo.
