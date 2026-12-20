# Proyecto Intermodular ASIR 2

Proyecto intermodular del grupo formado por Alejo Ruiz, Natalia Arce, Mateo Gutiérrez y Simón Jiménez.

La empresa del proyecto es **RyeNyt**, una aplicación de calificación de música: los usuarios puntúan y reseñan canciones y álbumes, consultan rankings y descubren música nueva a partir de las valoraciones de la comunidad.

## Módulos

- [`ASGBD/`](ASGBD/) — Base de datos interna de RyeNyt en AWS RDS: scripts SQL, roles, vistas y memoria.
- [`ASO/`](ASO/) — Administración de sistemas: librería y scripts de copias, comprobación y apagado, cron, user_data y la fase 2 con Lambda, systemd, CloudWatch y EFS.
- [`SAD/`](SAD/) — Web de RyeNyt y documentación de seguridad y protección de datos. Web publicada: https://alejor07.github.io/ProyectoASIR2/SAD/

## Estado actual (20 de diciembre de 2026)

| Módulo | Estado | Pendiente |
| --- | --- | --- |
| ASGBD | Scripts SQL y memoria completos | Ejecutarlos en la RDS MySQL 8, anotar qué miembro lleva cada función y guardar las capturas |
| ASO | Fase 1 y fase 2 preparadas: scripts, cron, user_data, Lambda, systemd, CloudWatch y EFS | Probarlo en las instancias AWS reales, repartir los apartados y guardar las evidencias |
| SAD | Web publicada y bloques A a I completos | Las tres capturas F12 del banner, cerrar la autoauditoría en clase y la etiqueta `entrega-final` |

Pendiente común: que cada miembro del equipo suba sus propios commits y
retoques, para que el historial muestre el trabajo repartido.

> Todos los datos de este repositorio son **inventados**. No se suben contraseñas, claves ni datos de personas reales.
