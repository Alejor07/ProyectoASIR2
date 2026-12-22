# ASGBD 26-27 · Proyecto Intermodular

## Parte 1: Base de datos de la empresa en AWS RDS

IES Miguel Herrero Pereda · Entrega según indique el profesorado

> Todos los datos de este repositorio son **inventados**. No hay contraseñas, claves ni datos de personas reales.

Se crea en **AWS RDS (MySQL 8)** la base de datos interna de **RyeNyt** (RyeNyt, S.L., empresa ficticia de calificación de música), con sus departamentos, empleados, clientes y evaluaciones, controlando **quién puede ver qué**: cada función de la empresa (Administración, Comercial, Evaluador musical y Dirección) tiene su rol, sus usuarios y sus vistas, y nadie accede a más datos de los que necesita (principio de mínimo privilegio). Esta base de datos se reutilizará en la **Parte 2** (migración a Amazon Aurora y monitorización).

La explicación completa está en la memoria: [`docs/memoria_base_de_datos.md`](docs/memoria_base_de_datos.md).

## Estructura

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

## Contenido

- [`sql/01_tablas_y_datos.sql`](sql/01_tablas_y_datos.sql) — Base de datos `ryenyt`: `departamento` (5 registros), `empleado` (12), `cliente` (15) y `evaluacion` (20), con InnoDB, `utf8mb4`, claves primarias y ajenas, `NOT NULL` y `UNIQUE` en DNI/NIE, NIF/CIF y emails. Reejecutable desde cero.
- [`sql/02_roles_y_usuarios.sql`](sql/02_roles_y_usuarios.sql) — Un rol por función, usuarios con nombre de persona y host limitado a la IP privada de administración, `SET DEFAULT ROLE` y permisos de escritura con `GRANT`. Sin contraseñas en el script: se generan con `IDENTIFIED BY RANDOM PASSWORD`.
- [`sql/03_vistas.sql`](sql/03_vistas.sql) — Vistas que ocultan columnas sensibles, combinan tablas con `JOIN`, resumen con `GROUP BY` y filtran filas según `CURRENT_USER()` (cada comercial ve solo sus clientes y cada evaluador solo sus evaluaciones). `SELECT` solo sobre las vistas de cada función.
- [`sql/04_cambios_y_bajas.sql`](sql/04_cambios_y_bajas.sql) — Cambio de puesto con `REVOKE` y baja con `ACCOUNT LOCK` + `DROP USER`, con `SHOW GRANTS` antes y después.
- [`docs/memoria_base_de_datos.md`](docs/memoria_base_de_datos.md) — Empresa y funciones, matriz de permisos, explicación de cada vista y respuestas a las preguntas de las tareas 3 y 4.
- [`docs/capturas/`](docs/capturas/) — Pruebas y evidencias (sin contraseñas).

## Orden de ejecución

Con el usuario maestro de la RDS, en este orden: `01` → `02` → `03` → `04`.

Antes de ejecutar el script 02 hay que sustituir la IP de ejemplo `10.0.1.50` por la IP privada real de la máquina de administración (también en el script 04) y guardar las contraseñas generadas en un gestor de contraseñas, sin capturarlas ni subirlas al repositorio.

## Estado y pendientes (20 de diciembre de 2026)

- [x] Scripts SQL completos y depurados: tablas y datos, roles y
  usuarios, vistas y cambios y bajas.
- [x] Memoria de la base de datos completa, con matriz de permisos y
  configuración de la RDS.
- [ ] Anotar qué miembro se encarga de cada función (en la memoria y en el registro individual).
- [ ] Crear la instancia RDS MySQL 8 (subred privada, sin acceso público, grupo de seguridad solo desde la máquina de administración, grupo de parámetros propio) y ejecutar los scripts.
- [ ] Guardar las capturas de evidencias en `docs/capturas/` (lista en el apartado 6 de la memoria).
- [ ] Snapshot de la instancia antes de borrarla, para la Parte 2.

## Criterios de evaluación (RA3)

| Criterio | Qué se evalúa | Peso | Tareas |
|---|---|---|---|
| 3.1 | Vistas personalizadas para cada tipo de usuario | 30 % | 3 |
| 3.3 | Definición y eliminación de cuentas de usuario | 20 % | 2 y 4 |
| 3.6 | Asignación y eliminación de privilegios | 30 % | 2, 3 y 4 |
| 3.8 | Cumplimiento de requisitos de seguridad | 20 % | 1 y 5 |
