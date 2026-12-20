# ASGBD 26-27 · Proyecto Intermodular
## Parte 1: Base de datos de la empresa en AWS RDS
 
IES Miguel Herrero Pereda · Entrega según indique el profesorado
 
> Todos los datos de este repositorio son **inventados**. No hay contraseñas, claves ni datos de personas reales.
 
---
 
## ¿Qué se hace en este trabajo?
 
Se crea en **AWS RDS (MySQL 8)** la base de datos interna de la empresa, con sus empleados y clientes, y se controla **quién puede ver qué**. Cada función de la empresa tiene su propio rol, su usuario y sus vistas, y nadie accede a más datos de los que necesita para su trabajo (principio de mínimo privilegio).
 
Esta base de datos se reutilizará en la **Parte 2** (migración a Amazon Aurora y monitorización).
 
Criterios de evaluación (RA3):
 
| Criterio | Qué se evalúa | Peso | Tareas |
|---|---|---|---|
| 3.1 | Vistas personalizadas para cada tipo de usuario | 30 % | 3 |
| 3.3 | Definición y eliminación de cuentas de usuario | 20 % | 2 y 4 |
| 3.6 | Asignación y eliminación de privilegios | 30 % | 2, 3 y 4 |
| 3.8 | Cumplimiento de requisitos de seguridad | 20 % | 1 y 5 |
 
---
 
## Índice
 
0. [Antes de empezar: entorno y costes](#0-antes-de-empezar-entorno-y-costes)
1. [Tarea 1: la base de datos de la empresa en RDS](#tarea-1-la-base-de-datos-de-la-empresa-en-rds)
2. [Tarea 2: roles y usuarios](#tarea-2-roles-y-usuarios)
3. [Tarea 3: vistas por función](#tarea-3-vistas-por-función)
4. [Tarea 4: cambios de puesto y bajas](#tarea-4-cambios-de-puesto-y-bajas)
5. [Tarea 5: comprobación de seguridad](#tarea-5-comprobación-de-seguridad)
6. [Organización del equipo](#organización-del-equipo)
7. [Entregables y estructura del repositorio](#entregables-y-estructura-del-repositorio)
8. [Niveles avanzados (opcionales)](#niveles-avanzados-opcionales)
 
---
 
## 0. Antes de empezar: entorno y costes
 
- Se trabaja en **AWS Academy (Learner Lab)**.
- Instancia más pequeña posible (db.t3 / db.t4g, micro o small), **Single-AZ**, 20 GB.
- Sin Multi-AZ, Performance Insights ni Enhanced Monitoring.
- Detener la instancia al acabar cada sesión (*Stop temporarily*).
- Hacer una **instantánea (snapshot)** antes de borrar la instancia: se necesitará en la Parte 2.
- Motor: **MySQL 8** (no MariaDB), por compatibilidad con Aurora.
 
---
 
## Tarea 1: la base de datos de la empresa en RDS
 
**Criterios:** 3.8 · **Trabajo en equipo**
 
1. **Crear la instancia RDS MySQL 8**
   - Separada de la base de datos de WordPress.
   - En subred privada, sin acceso público.
   - Grupo de seguridad: puerto 3306 **solo** desde la máquina de administración.
   - Grupo de subredes con al menos dos subredes privadas en zonas de disponibilidad distintas.
   - Usuario maestro distinto de `admin` y contraseña robusta.
   - Grupo de parámetros propio asociado a la instancia.
2. **Describir la empresa y sus funciones** (mínimo 3, cada una con necesidades de datos distintas).
3. **Diseñar las tablas** (InnoDB, `utf8mb4`, PK, FK, `NOT NULL`, `UNIQUE` en DNI/NIE, NIF/CIF y emails):
 
   | Tabla | Datos mínimos |
   |---|---|
   | Departamento | 3 |
   | Empleado | 10 |
   | Cliente | 15 |
   | Tabla de negocio (pedidos, contratos, proyectos…) | 20 |
 
4. **Script `.sql`** que cree tablas e inserte datos y pueda ejecutarse de nuevo desde cero.
 
---
 
## Tarea 2: roles y usuarios
 
**Criterios:** 3.3 · 3.6
 
1. **Matriz de permisos**: una fila por función, una columna por objeto (tablas y vistas), con nada / SELECT / INSERT / UPDATE / DELETE. Cada permiso de escritura justificado.
2. **Un rol por función** (`CREATE ROLE`) con sus permisos (`GRANT`). La lectura se da sobre **vistas**, no sobre tablas.
3. **Al menos un usuario por función**, con nombre de persona, contraseña robusta y host limitado a la IP privada de la máquina de administración (nunca `'%'`).
4. **Asignar el rol y activarlo** con `SET DEFAULT ROLE`; comprobar con `SELECT CURRENT_ROLE();`.
5. **Mostrar los permisos** de cada rol y usuario con `SHOW GRANTS`.
 
El usuario maestro solo se usa para administrar.
 
---
 
## Tarea 3: vistas por función
 
**Criterios:** 3.1 · 3.6
 
Al menos 3 vistas (una por función como mínimo) que cubran estos tres tipos:
 
| Tipo | Qué hace |
|---|---|
| Oculta columnas | Muestra una tabla sin sus datos sensibles |
| Combina tablas | Une varias tablas con `JOIN` |
| Resume datos | Usa `GROUP BY` y agregados, sin datos personales |
 
Para cada vista:
 
1. Explicar qué función la usa y por qué necesita esos datos y no otros.
2. Crearla con `CREATE VIEW` y dar `SELECT` solo al rol de esa función.
3. Mostrar su contenido conectado con un usuario de esa función.
4. Demostrar que ese usuario **no** puede consultar la tabla original (error de permisos).
 
Pregunta final: por qué las vistas son una capa de seguridad y qué significa `SQL SECURITY DEFINER`.
 
---
 
## Tarea 4: cambios de puesto y bajas
 
**Criterios:** 3.3 · 3.6
 
Mostrar `SHOW GRANTS` **antes y después** de cada caso:
 
1. **Cambio de puesto**: retirar el rol antiguo (`REVOKE`), asignar el nuevo y comprobar que ya no ve las vistas anteriores.
2. **Baja**: bloquear la cuenta (`ALTER USER … ACCOUNT LOCK`), comprobar que no puede conectarse y después eliminarla (`DROP USER`).
 
Pregunta: por qué una empresa puede preferir bloquear la cuenta un tiempo antes de borrarla.
 
---
 
## Tarea 5: comprobación de seguridad
 
**Criterios:** 3.8 · Una evidencia por punto
 
- [ ] La RDS no tiene acceso público y su grupo de seguridad solo admite el 3306 desde la máquina de administración.
- [ ] Desde un servidor web, la conexión a la RDS falla (demostrado).
- [ ] Ninguna cuenta, salvo la maestra, tiene host `'%'` (consulta a `mysql.user`).
- [ ] Ningún usuario de la empresa tiene `ALL PRIVILEGES` ni `WITH GRANT OPTION`.
- [ ] Nadie lee salarios ni IBAN directamente de las tablas, salvo la función que lo justifique.
- [ ] Ninguna contraseña aparece en la documentación, capturas ni scripts `.sql`.
 
---
 
## Organización del equipo
 
- La **Tarea 1** se hace en equipo.
- A partir de ahí, cada miembro se encarga de **al menos una función completa**: su rol, usuario, vista y pruebas.
- Se anota en la herramienta de gestión y en el registro individual.
- En la defensa, cualquiera debe saber explicar cualquier función.
- La calificación es **individual** (escala 0–3 por criterio).
 
---
 
## Entregables y estructura del repositorio
 
```
.
├── README.md
├── sql/
│   ├── 01_tablas_y_datos.sql     # estructura e inserción de datos
│   ├── 02_roles_y_usuarios.sql   # roles, usuarios (sin contraseñas), GRANT
│   ├── 03_vistas.sql             # vistas y permisos sobre ellas
│   └── 04_cambios_y_bajas.sql    # REVOKE, ACCOUNT LOCK, DROP USER
└── docs/
    ├── memoria_base_de_datos.md  # apartado «Base de datos» de la memoria
    └── capturas/                 # pruebas y evidencias (sin contraseñas)
```
 
**Apartado «Base de datos» de la memoria:**
 
- Descripción de la empresa y sus funciones.
- Matriz de permisos.
- Explicación de cada vista.
- Respuestas a las preguntas de las tareas 3 y 4.
 
**Capturas:**
 
- Contenido de tablas y vistas.
- Accesos denegados.
- `SHOW GRANTS` antes y después.
- Configuración de red de la RDS.
 
---
 
## Niveles avanzados (opcionales)
 
Para alcanzar el nivel 3 en los criterios correspondientes:
 
- **Tarea 1:** subred privada solo para datos, con tabla de rutas propia y sin salida a Internet.
- **Tarea 3:** vista que filtre filas según quién se conecta (`CURRENT_USER()`), por ejemplo cada comercial ve solo sus clientes.
- **Tarea 5:** `require_secure_transport` activado en el grupo de parámetros y demostración de que una conexión sin SSL se rechaza.
 

---

## Contenido entregado en esta carpeta

La estructura de arriba ya está creada, con este contenido:

- [`sql/01_tablas_y_datos.sql`](sql/01_tablas_y_datos.sql) — Base de datos `novatech` de la empresa ficticia **NovaTech Servicios Informáticos S.L.**: tablas `departamento` (4 registros), `empleado` (12), `cliente` (15) y `proyecto` (20), con InnoDB, `utf8mb4`, claves primarias y ajenas, `NOT NULL` y `UNIQUE` en DNI/NIE, NIF/CIF y emails. Reejecutable desde cero.
- [`sql/02_roles_y_usuarios.sql`](sql/02_roles_y_usuarios.sql) — Un rol por función (Administración, Comercial, Técnico y Dirección), usuarios con nombre de persona y host limitado a la IP privada de administración (sustituir la IP de ejemplo `10.0.1.50` antes de ejecutar), `SET DEFAULT ROLE` y permisos de escritura con `GRANT`. Sin contraseñas en el script: se generan con `IDENTIFIED BY RANDOM PASSWORD`.
- [`sql/03_vistas.sql`](sql/03_vistas.sql) — Vistas que ocultan columnas sensibles, combinan tablas con `JOIN`, resumen con `GROUP BY` y filtran filas según `CURRENT_USER()`; `SELECT` solo al rol de cada función.
- [`sql/04_cambios_y_bajas.sql`](sql/04_cambios_y_bajas.sql) — Cambio de puesto con `REVOKE` y baja con `ACCOUNT LOCK` + `DROP USER`, con `SHOW GRANTS` antes y después.
- [`docs/memoria_base_de_datos.md`](docs/memoria_base_de_datos.md) — Apartado «Base de datos» de la memoria: empresa y funciones, matriz de permisos, explicación de cada vista y respuestas a las preguntas de las tareas 3 y 4.
- [`docs/capturas/`](docs/capturas/) — Carpeta para las pruebas y evidencias (sin contraseñas); la lista de capturas a guardar está en el apartado 6 de la memoria.

**Orden de ejecución** (con el usuario maestro): `01` → `02` → `03` → `04`.
