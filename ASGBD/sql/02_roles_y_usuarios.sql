-- ============================================================
-- ASGBD · Tarea 2: roles, usuarios y permisos de escritura (GRANT)
-- Ejecutar DESPUÉS de 01_tablas_y_datos.sql, con el usuario maestro.
-- Los permisos de LECTURA se conceden sobre las vistas en
-- 03_vistas.sql, nunca directamente sobre las tablas.
--
-- SEGURIDAD:
--   * En este script NO hay ninguna contraseña. Cada usuario se crea
--     con IDENTIFIED BY RANDOM PASSWORD: MySQL genera una contraseña
--     robusta y la muestra UNA sola vez en el resultado. Hay que
--     guardarla en un gestor de contraseñas y NO capturarla ni
--     subirla al repositorio.
--   * El host 10.0.1.50 es un ejemplo: antes de ejecutar hay que
--     sustituirlo por la IP privada real de la máquina de
--     administración (también en 04_cambios_y_bajas.sql).
--     Nunca se usa '%' como host.
--   * Si este script se reejecuta, los usuarios ya existen y
--     MySQL NO vuelve a mostrar sus contraseñas. Si se pierde
--     alguna, se regenera con:
--       ALTER USER 'usuario'@'10.0.1.50' IDENTIFIED BY RANDOM PASSWORD;
-- ============================================================

USE ryenyt;

-- ------------------------------------------------------------
-- 1. Un rol por función de la plataforma RyeNyt
-- ------------------------------------------------------------
CREATE ROLE IF NOT EXISTS
    'rol_administracion',
    'rol_soporte',
    'rol_moderacion',
    'rol_analitica';

-- ------------------------------------------------------------
-- 2. Permisos de escritura de cada rol (mínimo privilegio)
--    Ningún rol recibe DELETE, ni ALL PRIVILEGES, ni
--    WITH GRANT OPTION. La lectura de datos se hace sobre las
--    vistas (script 03); la única excepción es SELECT sobre la
--    columna identificador de las tablas que cada rol actualiza,
--    porque MySQL lo exige para localizar la fila en el WHERE
--    de un UPDATE. Ese permiso no permite ver ningún dato.
-- ------------------------------------------------------------

-- Administración: da de alta y actualiza cuentas de usuario (sin
-- modificar password_hash ni fecha_alta) y asigna moderadores en
-- los reportes.
GRANT INSERT ON ryenyt.usuario TO 'rol_administracion';
GRANT UPDATE (nombre_usuario, email, plan, genero_favorito, estado)
    ON ryenyt.usuario TO 'rol_administracion';
GRANT UPDATE (moderador_asignado, estado)
    ON ryenyt.reporte TO 'rol_administracion';
GRANT SELECT (id_usuario) ON ryenyt.usuario TO 'rol_administracion';
GRANT SELECT (id_reporte) ON ryenyt.reporte TO 'rol_administracion';

-- Soporte: atiende incidencias de cuentas y solicitudes RGPD;
-- solo puede cambiar el estado y el plan de un usuario.
GRANT UPDATE (estado, plan) ON ryenyt.usuario TO 'rol_soporte';
GRANT SELECT (id_usuario)   ON ryenyt.usuario TO 'rol_soporte';

-- Moderación: revisa los reportes asignados y actualiza el estado
-- de moderación de las calificaciones (p. ej. ocultar spam o
-- calificaciones falsas). No puede editar textos, notas ni usuarios.
GRANT UPDATE (estado_moderacion) ON ryenyt.calificacion TO 'rol_moderacion';
GRANT UPDATE (estado, detalle)   ON ryenyt.reporte      TO 'rol_moderacion';
GRANT SELECT (id_calificacion)   ON ryenyt.calificacion TO 'rol_moderacion';
GRANT SELECT (id_reporte)        ON ryenyt.reporte      TO 'rol_moderacion';

-- Analítica: sin permisos de escritura. Solo consulta rankings y
-- resúmenes agregados que se le conceden en 03_vistas.sql.

-- ------------------------------------------------------------
-- 3. Cuentas de equipo en MySQL (al menos una por función)
--    Son cuentas de acceso a la BD, no filas de ninguna tabla
--    de empleados. Se incluyen dos cuentas para demostrar en
--    04_cambios_y_bajas.sql un cambio de rol (Pablo Navarro)
--    y una baja (Hugo Moreno).
-- ------------------------------------------------------------
CREATE USER IF NOT EXISTS 'marta.vidal'@'10.0.1.50'
    IDENTIFIED BY RANDOM PASSWORD;
CREATE USER IF NOT EXISTS 'elena.torres'@'10.0.1.50'
    IDENTIFIED BY RANDOM PASSWORD;
CREATE USER IF NOT EXISTS 'pablo.navarro'@'10.0.1.50'
    IDENTIFIED BY RANDOM PASSWORD;
CREATE USER IF NOT EXISTS 'lucia.martin'@'10.0.1.50'
    IDENTIFIED BY RANDOM PASSWORD;
CREATE USER IF NOT EXISTS 'hugo.moreno'@'10.0.1.50'
    IDENTIFIED BY RANDOM PASSWORD;
CREATE USER IF NOT EXISTS 'alvaro.campos'@'10.0.1.50'
    IDENTIFIED BY RANDOM PASSWORD;

-- ------------------------------------------------------------
-- 4. Asignar a cada cuenta el rol de su función y activarlo
--    por defecto al conectarse (SET DEFAULT ROLE)
-- ------------------------------------------------------------
GRANT 'rol_administracion' TO 'marta.vidal'@'10.0.1.50';
SET DEFAULT ROLE 'rol_administracion' TO 'marta.vidal'@'10.0.1.50';

GRANT 'rol_soporte' TO 'elena.torres'@'10.0.1.50';
SET DEFAULT ROLE 'rol_soporte' TO 'elena.torres'@'10.0.1.50';

GRANT 'rol_soporte' TO 'pablo.navarro'@'10.0.1.50';
SET DEFAULT ROLE 'rol_soporte' TO 'pablo.navarro'@'10.0.1.50';

GRANT 'rol_moderacion' TO 'lucia.martin'@'10.0.1.50';
SET DEFAULT ROLE 'rol_moderacion' TO 'lucia.martin'@'10.0.1.50';

GRANT 'rol_moderacion' TO 'hugo.moreno'@'10.0.1.50';
SET DEFAULT ROLE 'rol_moderacion' TO 'hugo.moreno'@'10.0.1.50';

GRANT 'rol_analitica' TO 'alvaro.campos'@'10.0.1.50';
SET DEFAULT ROLE 'rol_analitica' TO 'alvaro.campos'@'10.0.1.50';

-- ------------------------------------------------------------
-- 5. Comprobación: permisos de cada rol y de cada cuenta
--    (capturar para las evidencias, sin contraseñas)
-- ------------------------------------------------------------
SHOW GRANTS FOR 'rol_administracion';
SHOW GRANTS FOR 'rol_soporte';
SHOW GRANTS FOR 'rol_moderacion';
SHOW GRANTS FOR 'rol_analitica';

SHOW GRANTS FOR 'marta.vidal'@'10.0.1.50';
SHOW GRANTS FOR 'elena.torres'@'10.0.1.50';
SHOW GRANTS FOR 'lucia.martin'@'10.0.1.50';
SHOW GRANTS FOR 'alvaro.campos'@'10.0.1.50';

-- Ninguna cuenta de persona debe tener host '%'
-- (los roles aparecen con host '%' y la cuenta bloqueada: no
--  pueden iniciar sesión. En RDS también aparecerán las cuentas
--  del sistema, como rdsadmin, y el usuario maestro.)
SELECT user, host, account_locked
FROM mysql.user
WHERE user NOT IN ('mysql.sys', 'mysql.session', 'mysql.infoschema',
                   'rdsadmin', 'rdsrepladmin')
ORDER BY user, host;

-- Conectado como cada usuario, comprobar el rol activo con:
--   SELECT CURRENT_USER(), CURRENT_ROLE();
