# Memoria · Apartado «Base de datos»

> Todos los datos de esta base de datos son **inventados**. No hay contraseñas, claves ni datos de personas reales en el repositorio, en los scripts ni en las capturas.
>
> **Pendiente de confirmar con el equipo:** falta anotar qué miembro se encarga de cada función. El nombre de la empresa, **RyeNyt**, ya está unificado con el resto de módulos del proyecto intermodular.

## 1. Descripción de la aplicación y sus funciones

**RyeNyt** es una aplicación de calificación de música: los usuarios puntúan y reseñan canciones, álbumes, EPs y directos, consultan rankings de la comunidad y descubren música nueva. Los datos del catálogo musical (título, artista, género, portada, etc.) se consultan a través de una **API externa**, de modo que MySQL **no duplica** el catálogo: solo guarda los datos que genera la propia aplicación referenciando cada obra mediante `id_obra_api` y `tipo_obra`.

Aplicando el principio de **minimización de datos** (coherente con `SAD`), la base de datos `ryenyt` **no** almacena tablas de departamentos, empleados, nóminas, DNI, teléfonos, direcciones ni datos bancarios (IBAN), y no distingue clientes B2B facturados: almacena únicamente **usuarios**, **calificaciones** y **reportes** de moderación.

Las funciones de la plataforma, cada una con necesidades de datos distintas, son:

| Función | Qué hace | Qué datos necesita | Qué NO debe ver |
|---|---|---|---|
| **Administración** | Gestiona cuentas de usuario, planes y asignación de moderadores | Usuarios (con `email`, nunca `password_hash`), calificaciones, reportes completos y resúmenes | `password_hash` (nunca se expone en vistas) |
| **Soporte** | Atiende incidencias de cuentas, cambios de plan y solicitudes RGPD | Usuarios (con `email`, nunca `password_hash`), calificaciones publicadas y resúmenes básicos | `password_hash`, reportes internos y moderadores |
| **Moderación** | Revisa reportes de spam, contenido ofensivo o calificaciones falsas | Solo sus reportes asignados, usuarios sin `email` ni `password_hash`, calificaciones publicadas y resúmenes | `email` y `password_hash` de usuarios, reportes de otros moderadores |
| **Analítica** | Consulta rankings y métricas agregadas de la plataforma | Resúmenes por obra, plan/estado de usuarios, estado de calificaciones y reportes | Cualquier dato personal individual (`email`, `nombre_usuario`, `password_hash`) |

El diseño sigue el **principio de mínimo privilegio**: cada función accede solo a los datos que necesita, la lectura se concede sobre **vistas** y no sobre las tablas, y ningún usuario tiene `ALL PRIVILEGES` ni `WITH GRANT OPTION`. El usuario maestro solo se usa para administrar.

## 2. Diseño de las tablas

Script: [`sql/01_tablas_y_datos.sql`](../sql/01_tablas_y_datos.sql) — crea la base de datos `ryenyt` y las tablas e inserta los datos ficticios; puede ejecutarse de nuevo desde cero (borra y recrea `ryenyt`). Motor **InnoDB** y juego de caracteres **utf8mb4** en todas las tablas.

| Tabla | Columnas principales | Registros |
|---|---|---|
| `usuario` | `id_usuario` (PK), `nombre_usuario` (único), **`email`** (único), **`password_hash`** (simulado, nunca expuesto), `fecha_alta`, `plan` (`gratuito`/`premium`), `genero_favorito`, `estado` (`activo`/`suspendido`/`baja`) | 15 (los mismos de [`SAD/datos/clientes_ficticios.csv`](../../SAD/datos/clientes_ficticios.csv)) |
| `calificacion` | `id_calificacion` (PK), `id_usuario` (FK), `id_obra_api`, `tipo_obra` (`Álbum`/`Canción`/`EP`/`Directo`), `puntuacion` (0 a 10), `resena`, `fecha_calificacion`, `estado_moderacion` (`Pendiente`/`Publicada`/`Oculta`) | 20 |
| `reporte` | `id_reporte` (PK), `id_calificacion` (FK), `id_usuario_reporta` (FK), `motivo`, `detalle`, `fecha_reporte`, `estado` (`Pendiente`/`En revisión`/`Resuelto`/`Descartado`), `moderador_asignado` | 8 |

Todas las columnas obligatorias llevan `NOT NULL`, las relaciones se controlan con claves ajenas (`ON UPDATE CASCADE`, `ON DELETE RESTRICT`), `calificacion` impide duplicar el voto de un usuario sobre la misma obra (`UNIQUE (id_usuario, id_obra_api, tipo_obra)`), y hay restricciones `CHECK` para que `nombre_usuario` tenga al menos 3 caracteres y `puntuacion` esté entre 0 y 10.

## 3. Matriz de permisos

Script: [`sql/02_roles_y_usuarios.sql`](../sql/02_roles_y_usuarios.sql) (roles, cuentas y permisos de escritura) y [`sql/03_vistas.sql`](../sql/03_vistas.sql) (permisos de lectura sobre vistas).

En la matriz, `S` = SELECT, `I` = INSERT, `U` = UPDATE, `—` = sin permiso. **Nadie tiene DELETE, y la lectura de datos se hace sobre las vistas, no sobre las tablas** (con la única excepción de la columna identificador, nota ⁴).

| Objeto | Administración | Soporte | Moderación | Analítica |
|---|---|---|---|---|
| `usuario` (tabla) | I, U¹, S⁴ | U², S⁴ | — | — |
| `calificacion` (tabla) | — | — | U³, S⁴ | — |
| `reporte` (tabla) | U¹, S⁴ | — | U³, S⁴ | — |
| `v_usuarios_publico` | S | — | S | — |
| `v_usuarios_soporte` | S | S | — | — |
| `v_calificaciones_publicas` | S | S | S | — |
| `v_reportes_detalle` | S | — | — | — |
| `v_mis_reportes` | — | — | S | — |
| `v_ranking_obras` | S | S | — | S |
| `v_resumen_usuarios_plan` | S | S | — | S |
| `v_resumen_calificaciones_estado` | S | — | S | S |
| `v_resumen_reportes_estado` | S | — | S | S |

¹ Administración puede actualizar `nombre_usuario`, `email`, `plan`, `genero_favorito` y `estado` en `usuario` (nunca `password_hash` ni `fecha_alta`), y `moderador_asignado` y `estado` en `reporte`.
² Soporte solo puede actualizar `estado` y `plan` en `usuario`.
³ Moderación solo puede actualizar `estado_moderacion` en `calificacion`, y `estado` y `detalle` en `reporte` (no puede editar textos, notas ni usuarios).
⁴ `SELECT` solo sobre la columna identificador de la tabla (`id_usuario`, `id_calificacion` o `id_reporte`). MySQL lo exige para localizar la fila en el `WHERE` de un `UPDATE`; no permite leer ningún dato de la tabla, cuya lectura se hace siempre a través de las vistas.

Justificación de los permisos de escritura: Administración gestiona altas, datos de cuenta y asignación de moderadores; Soporte resuelve cambios de plan y estado de cuenta; Moderación solo cambia el estado de moderación de calificaciones y reportes; Analítica no escribe, solo consulta métricas agregadas.

### Roles y cuentas de equipo

Un rol por función (`rol_administracion`, `rol_soporte`, `rol_moderacion`, `rol_analitica`) y al menos una cuenta de acceso en MySQL por función (no son filas de una tabla de empleados), con el rol asignado y activado por defecto con `SET DEFAULT ROLE` (se comprueba con `SELECT CURRENT_ROLE();`):

| Cuenta MySQL | Función | Rol |
|---|---|---|
| `marta.vidal` | Administración | `rol_administracion` |
| `elena.torres` | Soporte | `rol_soporte` |
| `pablo.navarro` | Soporte → Moderación (cambio de rol, Tarea 4) | `rol_soporte` → `rol_moderacion` |
| `lucia.martin` | Moderación | `rol_moderacion` |
| `hugo.moreno` | Moderación (baja, Tarea 4) | `rol_moderacion` |
| `alvaro.campos` | Analítica | `rol_analitica` |

Reparto entre los miembros del equipo (cada uno se encarga de una función completa: rol, usuario, vista y pruebas; anotarlo también en el registro individual):

| Función | Miembro responsable |
|---|---|
| Administración | _pendiente de anotar_ |
| Soporte | _pendiente de anotar_ |
| Moderación | _pendiente de anotar_ |
| Analítica | _pendiente de anotar_ |

Seguridad de las cuentas:

- El host de cada cuenta está limitado a la **IP privada de la máquina de administración** (en el script figura `10.0.1.50` como ejemplo, a sustituir por la IP real antes de ejecutar). Nunca se usa `'%'`.
- **Ninguna contraseña está escrita en el repositorio**: los usuarios se crean con `IDENTIFIED BY RANDOM PASSWORD`, MySQL genera una contraseña robusta y la muestra una sola vez; se guarda en un gestor de contraseñas y no se captura. Si el script 02 se reejecuta, los usuarios ya existen y las contraseñas no se vuelven a mostrar: si se pierde alguna, se regenera con `ALTER USER ... IDENTIFIED BY RANDOM PASSWORD`.
- Los permisos de cada rol y cuenta se muestran con `SHOW GRANTS` al final del script 02.

## 4. Explicación de cada vista

Script: [`sql/03_vistas.sql`](../sql/03_vistas.sql). Se cubren los tres tipos básicos pedidos y el nivel avanzado de filtrar por usuario conectado.

| Vista | Tipo | Función que la usa | Por qué necesita esos datos y no otros |
|---|---|---|---|
| `v_usuarios_publico` | Oculta columnas | Administración, Moderación | Identifica cuentas por `nombre_usuario`, plan, género y estado; deja fuera `email` y `password_hash` |
| `v_usuarios_soporte` | Oculta columnas (sensible) | Administración, Soporte | Incluye `email` para gestionar cuentas y derechos RGPD, pero nunca expone `password_hash` |
| `v_calificaciones_publicas` | Combina tablas (`JOIN`) | Administración, Soporte, Moderación | Une `calificacion` con `usuario.nombre_usuario` solo para reseñas en estado `Publicada`, sin `email` ni `password_hash` |
| `v_reportes_detalle` | Combina tablas (`JOIN`) | Administración | Une `reporte`, `calificacion` y dos referencias a `usuario` (autor y reportante) para supervisar y asignar moderadores |
| `v_ranking_obras` | Resume (`GROUP BY`) | Analítica, Administración, Soporte | Agrupa calificaciones publicadas por `id_obra_api` y `tipo_obra`: total, media, mínima y máxima (los nombres se consultan en la API) |
| `v_resumen_usuarios_plan` | Resume (`GROUP BY`) | Analítica, Administración, Soporte | Cuenta usuarios por `plan` y `estado`, sin datos personales |
| `v_resumen_calificaciones_estado` | Resume (`GROUP BY`) | Analítica, Administración, Moderación | Número de calificaciones y nota media según `estado_moderacion` |
| `v_resumen_reportes_estado` | Resume (`GROUP BY`) | Analítica, Administración, Moderación | Número de reportes agrupados por `estado` y `motivo` |
| `v_mis_reportes` | Filtra filas por `USER()` (avanzado) | Moderación | Cada moderador ve solo los reportes que tiene asignados, sin `email` ni `password_hash` de los usuarios |

En `v_mis_reportes` se compara el nombre de usuario de la conexión autenticada, `SUBSTRING_INDEX(USER(), '@', 1)`, con `reporte.moderador_asignado` (se usa `USER()` en lugar de `CURRENT_USER()` porque, dentro de una vista `SQL SECURITY DEFINER`, `CURRENT_USER()` devuelve al creador de la vista). Así cada moderador ve únicamente sus casos sin necesidad de crear una vista por persona ni de mantener una tabla de empleados.

### Pregunta de la Tarea 3: ¿por qué las vistas son una capa de seguridad? ¿Qué significa `SQL SECURITY DEFINER`?

Las vistas son una capa de seguridad porque permiten dar acceso a **solo una parte** de los datos: se pueden ocultar columnas sensibles (`email`, `password_hash`), filtrar filas (cada moderador ve solo sus reportes y los rankings solo cuentan reseñas publicadas) y mostrar resúmenes sin datos personales. El usuario recibe `SELECT` sobre la vista, pero **ningún permiso de lectura de datos sobre la tabla original** (solo sobre su columna identificador, para poder actualizar filas), así que no puede saltarse el filtro consultando la tabla directamente: MySQL le devuelve un error de permisos.

`SQL SECURITY DEFINER` significa que la vista se ejecuta con los permisos de quien la creó (el *definer*, en nuestro caso el usuario maestro), no con los de quien la consulta. Gracias a eso, una cuenta sin permisos de lectura sobre `usuario` puede leer `v_usuarios_publico`, porque quien «lee» la tabla por dentro es el definer. La alternativa, `SQL SECURITY INVOKER`, ejecutaría la vista con los permisos de quien consulta, y entonces haría falta darle también acceso a las tablas, perdiendo la protección.

## 5. Cambios de rol y bajas

Script: [`sql/04_cambios_y_bajas.sql`](../sql/04_cambios_y_bajas.sql), con `SHOW GRANTS` antes y después de cada caso.

1. **Cambio de rol**: Pablo Navarro pasa de Soporte a Moderación. Se le retira el rol antiguo con `REVOKE 'rol_soporte'`, se le asigna `rol_moderacion`, se activa por defecto y se le asigna el reporte pendiente nº 8. A partir de ese momento ya no puede consultar `v_usuarios_soporte` (error de permisos) y sí `v_mis_reportes`, donde aparece el reporte asignado.
2. **Baja**: Hugo Moreno deja el equipo de moderación. Primero se bloquea su cuenta con `ALTER USER ... ACCOUNT LOCK` y se comprueba que no puede conectarse; después se elimina con `DROP USER`.

### Pregunta de la Tarea 4: ¿por qué bloquear la cuenta un tiempo antes de borrarla?

Porque el bloqueo corta el acceso **de inmediato** pero es reversible: si la baja es un error, si la persona vuelve, o si hay que revisar qué hizo con la cuenta (auditoría, traspaso de reportes pendientes), la cuenta y sus permisos siguen existiendo y se puede reactivar con `ACCOUNT UNLOCK`. Si se borra directamente, esa información se pierde y habría que recrear la cuenta desde cero. Además, mantenerla bloqueada un tiempo permite comprobar que ningún proceso o aplicación dependía de ella antes de eliminarla definitivamente.

## 6. Comprobación de seguridad (Tarea 5)

Configuración de la instancia RDS a documentar con capturas (pendiente de ejecutar en AWS Academy): instancia MySQL 8 separada de la de WordPress, clase más pequeña (db.t3/db.t4g micro o small), Single-AZ, 20 GB, sin Multi-AZ ni Performance Insights ni Enhanced Monitoring, en subred privada sin acceso público, grupo de subredes con al menos dos subredes privadas en zonas distintas, grupo de parámetros propio asociado, usuario maestro distinto de `admin`, instancia detenida al acabar cada sesión y snapshot antes de borrarla (se reutiliza en la Parte 2).

Evidencias a guardar en [`docs/capturas/`](capturas/) (sin contraseñas):

- [ ] La instancia RDS no tiene acceso público y su grupo de seguridad solo admite el puerto 3306 desde la máquina de administración.
- [ ] Desde un servidor web, la conexión a la RDS falla (captura del error).
- [ ] Ninguna cuenta de persona tiene host `'%'` (consulta a `mysql.user` del script 02; los roles aparecen con host `'%'` pero con la cuenta bloqueada y no pueden iniciar sesión, y en RDS aparecerán además las cuentas del sistema, como `rdsadmin`, y el usuario maestro).
- [ ] Ningún usuario tiene `ALL PRIVILEGES` ni `WITH GRANT OPTION` (`SHOW GRANTS` de los scripts 02 y 04).
- [ ] Nadie lee `password_hash` ni consulta directamente `usuario`, `calificacion` o `reporte` (capturas de los errores de permisos).
- [ ] Ninguna contraseña aparece en la documentación, capturas ni scripts `.sql`.
- [ ] _(Nivel avanzado, opcional)_ `require_secure_transport` activado en el grupo de parámetros y demostración de que una conexión sin SSL se rechaza.

## 7. Orden de ejecución de los scripts

Con el usuario maestro, en este orden:

1. `sql/01_tablas_y_datos.sql` — crea la base de datos `ryenyt`, las tablas y los datos inventados.
2. `sql/02_roles_y_usuarios.sql` — crea los roles y cuentas (sustituir antes la IP de ejemplo por la IP privada real) y concede los permisos de escritura. Guardar las contraseñas generadas en un gestor, sin capturarlas.
3. `sql/03_vistas.sql` — crea las vistas y concede `SELECT` a cada rol.
4. `sql/04_cambios_y_bajas.sql` — demostración de cambio de rol y baja (se ejecuta una vez; para repetirla hay que volver a ejecutar antes el script 02).
