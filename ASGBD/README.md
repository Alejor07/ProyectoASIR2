# ASGBD 26-27 · Proyecto Intermodular

## Parte 1: Base de datos de la empresa en AWS RDS

IES Miguel Herrero Pereda · Entrega según indique el profesorado

> Todos los datos de este repositorio son **inventados**. No hay contraseñas, claves ni datos de personas reales.

Se crea en **AWS RDS (MySQL 8)** la base de datos de **RyeNyt**, la aplicación de calificación de música del proyecto intermodular. Los datos del catálogo musical (títulos, artistas, géneros, portadas, etc.) se consultan mediante una **API externa**, por lo que la base de datos guarda únicamente lo propio de la aplicación: **usuarios** (con minimización de datos, sin DNI, teléfonos, direcciones ni IBAN), **calificaciones** y **reportes** de moderación. El acceso se controla por **mínimo privilegio**: cada función de la plataforma (Administración, Soporte, Moderación y Analítica) tiene su rol, sus cuentas y sus vistas. Esta base de datos se reutilizará en la **Parte 2** (migración a Amazon Aurora y monitorización).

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

- [`sql/01_tablas_y_datos.sql`](sql/01_tablas_y_datos.sql) — Base de datos `ryenyt`: `usuario` (15 registros, mismos que [`SAD/datos/clientes_ficticios.csv`](../SAD/datos/clientes_ficticios.csv)), `calificacion` (20) y `reporte` (8), con InnoDB, `utf8mb4`, claves primarias y ajenas, `NOT NULL`, `UNIQUE` y `CHECK`. Reejecutable desde cero.
- [`sql/02_roles_y_usuarios.sql`](sql/02_roles_y_usuarios.sql) — Cuatro roles (`rol_administracion`, `rol_soporte`, `rol_moderacion`, `rol_analitica`), cuentas de equipo con host limitado a la IP privada de administración, `SET DEFAULT ROLE` y permisos de escritura con `GRANT` (sin `DELETE`, `ALL PRIVILEGES` ni `WITH GRANT OPTION`). Sin contraseñas en el script: se generan con `IDENTIFIED BY RANDOM PASSWORD`.
- [`sql/03_vistas.sql`](sql/03_vistas.sql) — Vistas que ocultan columnas sensibles (`email`, `password_hash`), combinan tablas con `JOIN`, resumen con `GROUP BY` y filtran filas según `USER()` (cada moderador ve solo sus reportes asignados). `SELECT` solo sobre las vistas de cada función.
- [`sql/04_cambios_y_bajas.sql`](sql/04_cambios_y_bajas.sql) — Cambio de rol con `REVOKE` y baja con `ACCOUNT LOCK` + `DROP USER`, con `SHOW GRANTS` antes y después.
- [`docs/memoria_base_de_datos.md`](docs/memoria_base_de_datos.md) — Arquitectura con API musical, funciones, matriz de permisos, explicación de cada vista y respuestas a las preguntas de las tareas 3 y 4.
- [`docs/capturas/`](docs/capturas/) — Pruebas y evidencias (sin contraseñas).

## Orden de ejecución

Con el usuario maestro de la RDS, en este orden: `01` → `02` → `03` → `04`.

Antes de ejecutar el script 02 hay que sustituir la IP de ejemplo `10.0.1.50` por la IP privada real de la máquina de administración (también en el script 04) y guardar las contraseñas generadas en un gestor de contraseñas, sin capturarlas ni subirlas al repositorio.

## Estado y pendientes (20 de diciembre de 2026)

- [x] Scripts SQL adaptados al contexto real de RyeNyt (sin tablas de empleados ni clientes B2B, integrados con IDs externos de API musical): tablas y datos, roles y usuarios, vistas y cambios y bajas.
- [x] Memoria de la base de datos actualizada con matriz de permisos y configuración de la RDS.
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
