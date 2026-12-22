# H · Seguridad y normas de gestión

> Este documento describe las medidas de seguridad de RyeNyt conforme al artículo 32 RGPD, el control de acceso a la base de datos, las medidas previstas en AWS y la comparación entre ISO/IEC 27001 y el Esquema Nacional de Seguridad (ENS). Las medidas de cada tratamiento del [registro del bloque B](B_registro_tratamientos.md) se resumen al final.

## 1. Seguridad según el artículo 32 RGPD

El artículo 32 RGPD no impone una lista cerrada de medidas: pide medidas técnicas y organizativas apropiadas al riesgo, teniendo en cuenta el estado de la técnica, los costes y la naturaleza de los datos. Para RyeNyt, que trata cuentas de usuario, calificaciones, correos y, en su gestión interna, salarios e IBAN, las medidas son:

| Medida del art. 32 | Cómo se aplica en RyeNyt |
|---|---|
| Seudonimización y cifrado (32.1.a) | Contraseñas guardadas solo con hash, nunca en claro. HTTPS en toda la web y la aplicación, de modo que los datos viajan cifrados. Copias de seguridad cifradas. Los informes para sellos y artistas se elaboran con datos agregados y anónimos. |
| Confidencialidad, integridad, disponibilidad y resiliencia (32.1.b) | Acceso por roles con mínimo privilegio, segundo factor en cuentas de administración, registros de acceso y actualizaciones de seguridad. La web es estática y no recoge datos, lo que reduce la superficie de ataque. |
| Restauración tras un incidente (32.1.c) | Copias de seguridad automáticas y cifradas, con retención definida y pruebas de restauración. Si se restaura una copia anterior a una supresión, la supresión se reaplica antes de usar los datos. |
| Verificación y evaluación periódicas (32.1.d) | Revisión periódica de permisos y registros, autoauditoría anual de la web (bloque I) y actualización del registro de tratamientos cuando cambie algo. |

Medidas organizativas que completan las técnicas:

- **Mínimo privilegio:** cada persona accede solo a los datos que necesita para su función.
- **Confidencialidad del personal:** quien accede a datos personales está sujeto a deber de confidencialidad (art. 32.4).
- **Sin datos reales fuera de su sitio:** en el repositorio público solo hay datos ficticios; las contraseñas y claves nunca se suben al repositorio, se guardan en un gestor de contraseñas.
- **Minimización:** no se piden datos que no se necesitan, como se razonó en el CSV del bloque B.

### Brechas de seguridad

Si ocurre una violación de la seguridad de los datos personales, RyeNyt la notificará a la Agencia Española de Protección de Datos en un plazo máximo de **72 horas** desde que tenga constancia, salvo que sea improbable que suponga un riesgo para los derechos de las personas (art. 33 RGPD). Si el riesgo es alto, también se comunicará a los usuarios afectados en lenguaje claro (art. 34). Toda brecha, se notifique o no, quedará documentada internamente con sus hechos, efectos y medidas adoptadas.

## 2. Control de acceso a la base de datos

La base de datos de la aplicación de RyeNyt —`usuario`, `calificacion` y `reporte`, con referencias a obras de una API musical externa y sin tablas de empleados ni clientes B2B— se protege con el diseño del módulo ASGBD, que es la aplicación práctica del mínimo privilegio:

- **Un rol por función:** Administración (`rol_administracion`), Soporte (`rol_soporte`), Moderación (`rol_moderacion`) y Analítica (`rol_analitica`), cada uno con sus cuentas de acceso en MySQL y el rol activado por defecto.
- **Lectura solo sobre vistas:** nadie lee las tablas directamente. Las vistas ocultan columnas sensibles (`email` y `password_hash`, que nunca se expone) y filtran filas, de modo que cada moderador ve solo sus reportes asignados (`v_mis_reportes`) y Analítica solo consulta resúmenes agregados.
- **Escritura limitada por columnas:** por ejemplo, Soporte solo puede actualizar `estado` y `plan` en `usuario`, y Moderación solo actualiza `estado_moderacion` en `calificacion` y `estado`/`detalle` en `reporte`.
- **Sin permisos totales:** ningún usuario tiene `ALL PRIVILEGES` ni `WITH GRANT OPTION`, y nadie tiene `DELETE`.
- **Cambios y bajas controlados:** al cambiar de rol se revocan los roles antiguos y al dar de baja una cuenta se bloquea primero (`ACCOUNT LOCK`) y se elimina después (`DROP USER`), mostrando los permisos antes y después con `SHOW GRANTS`.
- **Acceso restringido por origen:** los usuarios de la base de datos solo pueden conectarse desde la máquina de administración, no desde cualquier sitio.

La matriz completa de permisos está en la memoria del módulo ASGBD.

## 3. Medidas en AWS

Cuando el proyecto pase a AWS, la infraestructura aplicará estas medidas, que ya están previstas en el diseño de ASGBD:

| Área | Medida |
|---|---|
| Red | Base de datos RDS MySQL en **subred privada**, sin acceso público, con grupo de subredes en al menos dos zonas de disponibilidad. Grupo de seguridad que solo permite el puerto 3306 desde la máquina de administración. |
| Cuentas | Usuario maestro distinto de `admin`, contraseña robusta guardada en gestor de contraseñas y nunca documentada en el repositorio. Cuentas IAM individuales con segundo factor y permisos mínimos; nada de usar la cuenta raíz a diario. |
| Cifrado | Cifrado en reposo de la base de datos y de las copias, y conexiones cifradas con TLS (`require_secure_transport`). |
| Copias | Copias automáticas con retención definida y snapshot antes de borrar la instancia. Pruebas de restauración periódicas. |
| Registro y vigilancia | Registros de acceso y de actividad guardados y revisados; alertas ante accesos inusuales. |
| Actualizaciones | Grupo de parámetros propio y mantenimiento programado de la instancia RDS. |
| Secretos | Contraseñas generadas sin escribirlas en scripts (`IDENTIFIED BY RANDOM PASSWORD`) y guardadas fuera del repositorio. |

La responsabilidad es compartida: AWS protege la infraestructura física y la plataforma, y RyeNyt es responsable de la configuración, las cuentas, los permisos y los datos que sube.

## 4. ISO/IEC 27001 frente a ENS

| Aspecto | ISO/IEC 27001 | Esquema Nacional de Seguridad (ENS) |
|---|---|---|
| Qué es | Norma internacional de sistemas de gestión de seguridad de la información (SGSI) | Marco español de seguridad para la Administración pública y sus proveedores, regulado por el Real Decreto 311/2022 |
| Ámbito | Cualquier organización, pública o privada, en todo el mundo | Administraciones públicas españolas y empresas que les prestan servicios |
| Enfoque | Sistema de gestión: análisis de riesgos, controles del anexo A, mejora continua y auditoría | Categorías de sistemas (básica, media, alta) con medidas de seguridad exigidas según la categoría |
| Certificación | Voluntaria, emitida por entidades certificadoras acreditadas | Conformidad obligatoria para su ámbito, con auditorías según la categoría |
| Relación con el RGPD | Ayuda a demostrar las medidas del art. 32, pero no sustituye al RGPD | También ayuda a cumplir el art. 32 en el sector público |

**Qué le conviene a RyeNyt:** como empresa privada que no presta servicios a la Administración, el ENS no le es obligatorio. La referencia útil es **ISO/IEC 27001** como guía de buenas prácticas: aunque certificarse sería desproporcionado para una empresa pequeña que empieza, su enfoque de analizar riesgos, aplicar controles y revisar periódicamente es el mismo que pide el artículo 32 RGPD. Si algún día RyeNyt trabajara para una administración pública, tendría que adaptarse al ENS en la categoría que correspondiera al servicio.

## 5. Medidas por tratamiento

Resumen de las medidas de seguridad de cada tratamiento del [registro del bloque B](B_registro_tratamientos.md), para completar su apartado de medidas:

| Tratamiento | Medidas principales |
|---|---|
| Cuentas y calificaciones | HTTPS, contraseñas con hash, acceso por roles, copias cifradas, informes a clientes solo agregados |
| Contactos y colaboraciones | Buzón con acceso limitado al equipo comercial y segundo factor |
| Boletín | Lista con acceso restringido, baja inmediata y enlace de baja en cada envío |
| Seguridad de la web | Registros de 90 días con acceso solo para Plataforma y Datos |
| Analítica | Cookie bloqueada hasta el consentimiento, retirada fácil y analítica simulada sin envío externo |
| Clientes y proyectos | Gestión separada de la BD de la aplicación, acceso restringido y mínimo privilegio |
| Empleados y nóminas | Solo Administración accede a salarios e IBAN; no se almacenan en la BD MySQL de ASGBD |
