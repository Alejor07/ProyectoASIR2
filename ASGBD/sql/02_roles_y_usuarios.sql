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
-- 1. Un rol por función de la empresa
-- ------------------------------------------------------------
CREATE ROLE IF NOT EXISTS
    'rol_administracion',
    'rol_comercial',
    'rol_evaluador',
    'rol_direccion';

-- ------------------------------------------------------------
-- 2. Permisos de escritura de cada rol (mínimo privilegio)
--    Ningún rol recibe DELETE, ni ALL PRIVILEGES, ni
--    WITH GRANT OPTION. La lectura de datos se hace sobre las
--    vistas (script 03); la única excepción es SELECT sobre la
--    columna identificador de las tablas que cada rol actualiza,
--    porque MySQL lo exige para localizar la fila en el WHERE
--    de un UPDATE. Ese permiso no permite ver ningún dato.
-- ------------------------------------------------------------

-- Administración: da de alta y modifica departamentos, empleados
-- (incluidos salario e IBAN de nómina) y clientes.
GRANT INSERT, UPDATE ON ryenyt.departamento TO 'rol_administracion';
GRANT INSERT, UPDATE ON ryenyt.empleado     TO 'rol_administracion';
GRANT INSERT, UPDATE ON ryenyt.cliente      TO 'rol_administracion';
GRANT SELECT (id_departamento) ON ryenyt.departamento TO 'rol_administracion';
GRANT SELECT (id_empleado)     ON ryenyt.empleado     TO 'rol_administracion';
GRANT SELECT (id_cliente)      ON ryenyt.cliente      TO 'rol_administracion';

-- Comercial: da de alta clientes musicales y encargos de
-- evaluación y actualiza sus datos.
-- En cliente no puede modificar el NIF/CIF ni el IBAN ya registrados.
GRANT INSERT ON ryenyt.cliente TO 'rol_comercial';
GRANT UPDATE (nombre_razon_social, email, telefono, direccion,
              forma_pago, id_empleado_atencion)
    ON ryenyt.cliente TO 'rol_comercial';
GRANT INSERT, UPDATE ON ryenyt.evaluacion TO 'rol_comercial';
GRANT SELECT (id_cliente)  ON ryenyt.cliente  TO 'rol_comercial';
GRANT SELECT (id_evaluacion) ON ryenyt.evaluacion TO 'rol_comercial';

-- Evaluador musical: solo actualiza el avance y la nota de
-- las evaluaciones que lleva; no puede crear encargos ni
-- tocar importes.
GRANT UPDATE (estado, fecha_fin_prevista, nota_media,
              num_calificaciones, descripcion)
    ON ryenyt.evaluacion TO 'rol_evaluador';
GRANT SELECT (id_evaluacion) ON ryenyt.evaluacion TO 'rol_evaluador';

-- Dirección: sin permisos de escritura. Solo consulta los resúmenes
-- que se le conceden en 03_vistas.sql.

-- ------------------------------------------------------------
-- 3. Usuarios (al menos uno por función, con nombre de persona)
--    Se incluyen además dos usuarios para demostrar en
--    04_cambios_y_bajas.sql un cambio de puesto (Pablo Navarro)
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
-- 4. Asignar a cada usuario el rol de su función y activarlo
--    por defecto al conectarse (SET DEFAULT ROLE)
-- ------------------------------------------------------------
GRANT 'rol_administracion' TO 'marta.vidal'@'10.0.1.50';
SET DEFAULT ROLE 'rol_administracion' TO 'marta.vidal'@'10.0.1.50';

GRANT 'rol_comercial' TO 'elena.torres'@'10.0.1.50';
SET DEFAULT ROLE 'rol_comercial' TO 'elena.torres'@'10.0.1.50';

GRANT 'rol_comercial' TO 'pablo.navarro'@'10.0.1.50';
SET DEFAULT ROLE 'rol_comercial' TO 'pablo.navarro'@'10.0.1.50';

GRANT 'rol_evaluador' TO 'lucia.martin'@'10.0.1.50';
SET DEFAULT ROLE 'rol_evaluador' TO 'lucia.martin'@'10.0.1.50';

GRANT 'rol_evaluador' TO 'hugo.moreno'@'10.0.1.50';
SET DEFAULT ROLE 'rol_evaluador' TO 'hugo.moreno'@'10.0.1.50';

GRANT 'rol_direccion' TO 'alvaro.campos'@'10.0.1.50';
SET DEFAULT ROLE 'rol_direccion' TO 'alvaro.campos'@'10.0.1.50';

-- ------------------------------------------------------------
-- 5. Comprobación: permisos de cada rol y de cada usuario
--    (capturar para las evidencias, sin contraseñas)
-- ------------------------------------------------------------
SHOW GRANTS FOR 'rol_administracion';
SHOW GRANTS FOR 'rol_comercial';
SHOW GRANTS FOR 'rol_evaluador';
SHOW GRANTS FOR 'rol_direccion';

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
