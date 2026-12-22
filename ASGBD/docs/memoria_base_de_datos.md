# Memoria · Apartado «Base de datos»

> Todos los datos de esta base de datos son **inventados**. No hay contraseñas, claves ni datos de personas reales en el repositorio, en los scripts ni en las capturas.
>
> **Pendiente de confirmar con el equipo:** falta anotar qué miembro se encarga de cada función. El nombre de la empresa, **RyeNyt**, ya está unificado con el resto de módulos del proyecto intermodular.

## 1. Descripción de la empresa y sus funciones

La empresa ficticia es **RyeNyt, S.L.**, la empresa de **RyeNyt**, una aplicación de calificación de música: los usuarios puntúan y reseñan canciones y álbumes, consultan rankings de la comunidad y descubren música nueva. Sus clientes son sellos, artistas, festivales, salas, medios y otros negocios musicales que contratan fichas verificadas, informes de calificaciones y campañas de descubrimiento. Su base de datos interna, `ryenyt`, guarda los departamentos, los empleados, los clientes y las evaluaciones de obras musicales que se realizan para cada cliente.

Las funciones de la empresa, cada una con necesidades de datos distintas, son:

| Función | Qué hace | Qué datos necesita | Qué NO debe ver |
|---|---|---|---|
| **Administración** | Nóminas, contabilidad y gestión administrativa | Empleados completos (incluidos salario e IBAN de nómina), clientes y evaluaciones | — (es la única función con acceso a salarios e IBAN) |
| **Comercial** | Capta clientes musicales y vende encargos de evaluación | Solo sus clientes (sin IBAN), las evaluaciones de esos clientes y su importe, contacto de empleados | Salarios, DNI e IBAN de empleados; IBAN y datos de clientes que no atiende |
| **Evaluador** | Evalúa obras y catálogos musicales y controla sus calificaciones | Solo sus evaluaciones, contacto de empleados | Datos de clientes más allá del nombre, salarios, DNI, IBAN e importes |
| **Dirección** | Supervisa la empresa | Resúmenes por departamento, por estado de evaluación e importe por cliente; detalle de evaluaciones | Datos personales y bancarios individuales |

El diseño sigue el **principio de mínimo privilegio**: cada función accede solo a los datos que necesita, la lectura se concede sobre **vistas** y no sobre las tablas, y ningún usuario tiene `ALL PRIVILEGES` ni `WITH GRANT OPTION`. El usuario maestro solo se usa para administrar.

## 2. Diseño de las tablas

Script: [`sql/01_tablas_y_datos.sql`](../sql/01_tablas_y_datos.sql) — crea la base de datos y las tablas e inserta los datos; puede ejecutarse de nuevo desde cero (borra y recrea `ryenyt`). Motor **InnoDB** y juego de caracteres **utf8mb4** en todas las tablas.

| Tabla | Columnas principales | Registros |
|---|---|---|
| `departamento` | identificador, nombre (único), descripción | 5 |
| `empleado` | identificador, nombre, apellidos, DNI/NIE (único), email corporativo (único), teléfono, puesto, fecha de alta, **salario mensual**, **IBAN de la nómina**, departamento (FK) | 12 |
| `cliente` | identificador, nombre o razón social, NIF/CIF (único), email (único), teléfono, dirección, **IBAN**, forma de pago, fecha de alta, empleado que lo atiende (FK) | 15 |
| `evaluacion` (tabla de negocio: encargos de calificación musical) | identificador, título de la obra, tipo de obra, artista, género, cliente (FK), evaluador responsable (FK), fecha de inicio, fecha fin prevista, importe, estado, nota media, número de calificaciones, descripción | 20 |

Todas las columnas obligatorias llevan `NOT NULL`, las relaciones se controlan con claves ajenas (`ON UPDATE CASCADE`, `ON DELETE RESTRICT`) y hay restricciones `CHECK` para que el salario sea positivo, el importe no sea negativo y la fecha fin no sea anterior a la de inicio.

## 3. Matriz de permisos

Script: [`sql/02_roles_y_usuarios.sql`](../sql/02_roles_y_usuarios.sql) (roles, usuarios y permisos de escritura) y [`sql/03_vistas.sql`](../sql/03_vistas.sql) (permisos de lectura sobre vistas).

En la matriz, `S` = SELECT, `I` = INSERT, `U` = UPDATE, `—` = sin permiso. **Nadie tiene DELETE, y la lectura de datos se hace sobre las vistas, no sobre las tablas** (con la única excepción del identificador, nota ³).

| Objeto | Administración | Comercial | Evaluador | Dirección |
|---|---|---|---|---|
| `departamento` (tabla) | I, U, S³ | — | — | — |
| `empleado` (tabla) | I, U, S³ | — | — | — |
| `cliente` (tabla) | I, U, S³ | I, U¹, S³ | — | — |
| `evaluacion` (tabla) | — | I, U, S³ | U², S³ | — |
| `v_nominas` | S | — | — | — |
| `v_empleados_contacto` | S | S | S | — |
| `v_clientes_sin_iban` | S | — | — | — |
| `v_mis_clientes` | — | S | — | — |
| `v_evaluaciones_mis_clientes` | — | S | — | — |
| `v_importe_mis_clientes` | — | S | — | — |
| `v_evaluaciones_detalle` | S | — | — | S |
| `v_mis_evaluaciones` | — | — | S | — |
| `v_resumen_departamentos` | S | — | — | S |
| `v_resumen_evaluaciones_estado` | — | — | — | S |
| `v_importe_por_cliente` | — | — | — | S |

¹ Comercial no puede modificar el NIF/CIF ni el IBAN de un cliente ya registrado (permiso de UPDATE por columnas).
² Evaluador solo puede actualizar `estado`, `fecha_fin_prevista` y `descripcion` de las evaluaciones (permiso de UPDATE por columnas: estado, fecha fin prevista, nota media, número de calificaciones y descripción).
³ `SELECT` solo sobre la columna identificador de la tabla (`id_departamento`, `id_empleado`, `id_cliente` o `id_evaluacion`). MySQL lo exige para localizar la fila en el `WHERE` de un `UPDATE`; no permite ver ningún dato de la tabla, cuya lectura se hace siempre a través de las vistas.

Justificación de los permisos de escritura: Administración da de alta empleados y clientes y mantiene sus datos; Comercial registra clientes y evaluaciones nuevos; Evaluador actualiza el avance de su trabajo; Dirección no escribe, solo consulta resúmenes.

### Roles y usuarios

Un rol por función (`rol_administracion`, `rol_comercial`, `rol_evaluador`, `rol_direccion`) y al menos un usuario con nombre de persona por función, con el rol asignado y activado por defecto con `SET DEFAULT ROLE` (se comprueba con `SELECT CURRENT_ROLE();`):

| Usuario | Función | Rol |
|---|---|---|
| `marta.vidal` | Administración | `rol_administracion` |
| `elena.torres` | Comercial | `rol_comercial` |
| `pablo.navarro` | Comercial → Evaluador musical (cambio de puesto, Tarea 4) | `rol_comercial` → `rol_evaluador` |
| `lucia.martin` | Evaluador | `rol_evaluador` |
| `hugo.moreno` | Evaluador (baja, Tarea 4) | `rol_evaluador` |
| `alvaro.campos` | Dirección | `rol_direccion` |

Reparto entre los miembros del equipo (cada uno se encarga de una función completa: rol, usuario, vista y pruebas; anotarlo también en el registro individual):

| Función | Miembro responsable |
|---|---|
| Administración | _pendiente de anotar_ |
| Comercial | _pendiente de anotar_ |
| Evaluador | _pendiente de anotar_ |
| Dirección | _pendiente de anotar_ |

Seguridad de las cuentas:

- El host de cada usuario está limitado a la **IP privada de la máquina de administración** (en el script figura `10.0.1.50` como ejemplo, a sustituir por la IP real antes de ejecutar). Nunca se usa `'%'`.
- **Ninguna contraseña está escrita en el repositorio**: los usuarios se crean con `IDENTIFIED BY RANDOM PASSWORD`, MySQL genera una contraseña robusta y la muestra una sola vez; se guarda en un gestor de contraseñas y no se captura. Si el script 02 se reejecuta, los usuarios ya existen y las contraseñas no se vuelven a mostrar: si se pierde alguna, se regenera con `ALTER USER ... IDENTIFIED BY RANDOM PASSWORD`.
- Los permisos de cada rol y usuario se muestran con `SHOW GRANTS` al final del script 02.

## 4. Explicación de cada vista

Script: [`sql/03_vistas.sql`](../sql/03_vistas.sql). Se cubren los tres tipos pedidos y el nivel avanzado de filtrar por usuario conectado.

| Vista | Tipo | Función que la usa | Por qué necesita esos datos y no otros |
|---|---|---|---|
| `v_empleados_contacto` | Oculta columnas | Comercial, Evaluador, Administración | Para contactar con compañeros basta nombre, email, teléfono, puesto y departamento; el DNI, el salario y el IBAN quedan fuera |
| `v_clientes_sin_iban` | Oculta columnas | Administración | Para gestionar la cartera completa se necesitan los datos de contacto y la forma de pago, pero no el IBAN del cliente |
| `v_evaluaciones_detalle` | Combina tablas (`JOIN`) | Administración, Dirección | Muestra cada evaluación con su obra, artista, género, cliente, evaluador y departamento sin consultar tres tablas ni exponer datos sensibles. Comercial y Evaluador no la tienen: ven solo lo suyo con las vistas filtradas |
| `v_nominas` | Oculta columnas (sensible) | Solo Administración | Es la única vista con salario mensual e IBAN, porque Administración los necesita para pagar las nóminas; incluye la antigüedad en años calculada con `TIMESTAMPDIFF` |
| `v_resumen_departamentos` | Resume (`GROUP BY`) | Dirección, Administración | Plantilla y coste salarial por departamento, sin datos de ninguna persona |
| `v_resumen_evaluaciones_estado` | Resume (`GROUP BY`) | Dirección | Número de evaluaciones, importe total, nota media promedio y total de calificaciones por estado |
| `v_importe_por_cliente` | Resume (`GROUP BY`) | Dirección | Cuánto factura cada cliente, sin ver su IBAN |
| `v_mis_clientes` | Filtra filas por `CURRENT_USER()` (avanzado) | Comercial | Cada comercial ve solo los clientes que atiende él, sin su IBAN |
| `v_evaluaciones_mis_clientes` | Filtra filas por `CURRENT_USER()` (avanzado) | Comercial | Cada comercial ve solo las evaluaciones de sus clientes, con su obra, importe, estado y nota media |
| `v_importe_mis_clientes` | Filtra filas por `CURRENT_USER()` y resume (avanzado) | Comercial | Importe total solo de los clientes de cada comercial |
| `v_mis_evaluaciones` | Filtra filas por `CURRENT_USER()` (avanzado) | Evaluador | Cada evaluador ve solo las evaluaciones de las que es responsable, con la nota media de cada obra |

En `v_mis_clientes` y `v_mis_evaluaciones` se compara el nombre de usuario de la conexión, `SUBSTRING_INDEX(CURRENT_USER(), '@', 1)`, con la parte local del email corporativo del empleado. Como los usuarios se llaman igual que la parte local del email (`elena.torres` ↔ `elena.torres@ryenyt-ejemplo.es`), cada persona ve únicamente sus filas sin necesidad de una vista por persona.

### Pregunta de la Tarea 3: ¿por qué las vistas son una capa de seguridad? ¿Qué significa `SQL SECURITY DEFINER`?

Las vistas son una capa de seguridad porque permiten dar acceso a **solo una parte** de los datos: se pueden ocultar columnas sensibles (salario, IBAN, DNI), filtrar filas (cada comercial ve solo sus clientes) y mostrar resúmenes sin datos personales. El usuario recibe `SELECT` sobre la vista, pero **ningún permiso de lectura de datos sobre la tabla original** (solo sobre su columna identificador, para poder actualizar filas), así que no puede saltarse el filtro consultando la tabla directamente: MySQL le devuelve un error de permisos.

`SQL SECURITY DEFINER` significa que la vista se ejecuta con los permisos de quien la creó (el *definer*, en nuestro caso el usuario maestro), no con los de quien la consulta. Gracias a eso, un usuario sin permisos sobre `empleado` puede leer `v_empleados_contacto`, porque quien «lee» la tabla por dentro es el definer. La alternativa, `SQL SECURITY INVOKER`, ejecutaría la vista con los permisos de quien consulta, y entonces haría falta darle también acceso a las tablas, perdiendo la protección.

## 5. Cambios de puesto y bajas

Script: [`sql/04_cambios_y_bajas.sql`](../sql/04_cambios_y_bajas.sql), con `SHOW GRANTS` antes y después de cada caso.

1. **Cambio de puesto**: Pablo Navarro pasa de Comercial a Evaluador musical. Se le retira el rol antiguo con `REVOKE 'rol_comercial'`, se le asigna `rol_evaluador`, se activa por defecto y se le asigna su primer encargo (la revisión de integridad del catálogo). A partir de ese momento ya no puede consultar `v_mis_clientes` ni `v_evaluaciones_mis_clientes` (error de permisos) y sí `v_mis_evaluaciones`, donde aparece su encargo.
2. **Baja**: Hugo Moreno deja la empresa. Primero se bloquea su cuenta con `ALTER USER ... ACCOUNT LOCK` y se comprueba que no puede conectarse; después se elimina con `DROP USER`.

### Pregunta de la Tarea 4: ¿por qué bloquear la cuenta un tiempo antes de borrarla?

Porque el bloqueo corta el acceso **de inmediato** pero es reversible: si la baja es un error, si la persona vuelve, o si hay que revisar qué hizo con la cuenta (auditoría, traspaso de tareas), la cuenta y sus permisos siguen existiendo y se puede reactivar con `ACCOUNT UNLOCK`. Si se borra directamente, esa información se pierde y habría que recrear la cuenta desde cero. Además, mantenerla bloqueada un tiempo permite comprobar que ningún proceso o aplicación dependía de ella antes de eliminarla definitivamente.

## 6. Comprobación de seguridad (Tarea 5)

Configuración de la instancia RDS a documentar con capturas (pendiente de ejecutar en AWS Academy): instancia MySQL 8 separada de la de WordPress, clase más pequeña (db.t3/db.t4g micro o small), Single-AZ, 20 GB, sin Multi-AZ ni Performance Insights ni Enhanced Monitoring, en subred privada sin acceso público, grupo de subredes con al menos dos subredes privadas en zonas distintas, grupo de parámetros propio asociado, usuario maestro distinto de `admin`, instancia detenida al acabar cada sesión y snapshot antes de borrarla (se reutiliza en la Parte 2).

Evidencias a guardar en [`docs/capturas/`](capturas/) (sin contraseñas):

- [ ] La instancia RDS no tiene acceso público y su grupo de seguridad solo admite el puerto 3306 desde la máquina de administración.
- [ ] Desde un servidor web, la conexión a la RDS falla (captura del error).
- [ ] Ninguna cuenta de persona tiene host `'%'` (consulta a `mysql.user` del script 02; los roles aparecen con host `'%'` pero con la cuenta bloqueada y no pueden iniciar sesión, y en RDS aparecerán además las cuentas del sistema, como `rdsadmin`, y el usuario maestro).
- [ ] Ningún usuario de la empresa tiene `ALL PRIVILEGES` ni `WITH GRANT OPTION` (`SHOW GRANTS` de los scripts 02 y 04).
- [ ] Nadie lee salarios ni IBAN directamente de las tablas: solo Administración, y a través de `v_nominas` (capturas de los errores al consultar `empleado` y `cliente` como comercial/evaluador).
- [ ] Ninguna contraseña aparece en la documentación, capturas ni scripts `.sql`.
- [ ] _(Nivel avanzado, opcional)_ `require_secure_transport` activado en el grupo de parámetros y demostración de que una conexión sin SSL se rechaza.

## 7. Orden de ejecución de los scripts

Con el usuario maestro, en este orden:

1. `sql/01_tablas_y_datos.sql` — crea la base de datos `ryenyt`, las tablas y los datos inventados.
2. `sql/02_roles_y_usuarios.sql` — crea los roles y usuarios (sustituir antes la IP de ejemplo por la IP privada real) y concede los permisos de escritura. Guardar las contraseñas generadas en un gestor, sin capturarlas.
3. `sql/03_vistas.sql` — crea las vistas y concede `SELECT` a cada rol.
4. `sql/04_cambios_y_bajas.sql` — demostración de cambio de puesto y baja (se ejecuta una vez; para repetirla hay que volver a ejecutar antes el script 02).
