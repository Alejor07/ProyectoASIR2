-- ============================================================
-- ASGBD · Tarea 4: cambios de puesto y bajas
-- Ejecutar DESPUÉS de 02_roles_y_usuarios.sql y 03_vistas.sql,
-- con el usuario maestro. Es un script de demostración: se
-- ejecuta una vez (para repetirlo hay que volver a crear los
-- usuarios de ejemplo ejecutando antes el script 02).
-- En cada caso se muestran los permisos ANTES y DESPUÉS con
-- SHOW GRANTS, para capturarlos como evidencia.
-- ============================================================

USE ryenyt;

-- ------------------------------------------------------------
-- Caso 1: cambio de puesto
-- Pablo Navarro pasa de Comercial a Evaluador musical.
-- ------------------------------------------------------------

-- Permisos antes del cambio
SHOW GRANTS FOR 'pablo.navarro'@'10.0.1.50';

-- Se le retira el rol antiguo y se le asigna el nuevo,
-- activándolo por defecto.
REVOKE 'rol_comercial' FROM 'pablo.navarro'@'10.0.1.50';
GRANT 'rol_evaluador' TO 'pablo.navarro'@'10.0.1.50';
SET DEFAULT ROLE 'rol_evaluador' TO 'pablo.navarro'@'10.0.1.50';

-- Permisos después del cambio
SHOW GRANTS FOR 'pablo.navarro'@'10.0.1.50';

-- Como evaluador se le asigna su primer encargo, para que su
-- vista v_mis_evaluaciones no salga vacía en la comprobación.
UPDATE ryenyt.evaluacion
SET id_empleado_responsable = 8   -- Pablo Navarro
WHERE id_evaluacion = 20;         -- Respaldo del Catálogo

-- Comprobación conectado como pablo.navarro:
--   SELECT CURRENT_ROLE();                  -- rol_evaluador
--   SELECT * FROM ryenyt.v_mis_evaluaciones; -- ahora sí, con su encargo
--   SELECT * FROM ryenyt.v_mis_clientes;  -- ERROR: ya no es comercial
--   SELECT * FROM ryenyt.v_evaluaciones_mis_clientes; -- ERROR de permisos

-- ------------------------------------------------------------
-- Caso 2: baja de un empleado
-- Hugo Moreno deja la empresa. Primero se bloquea su cuenta
-- (ACCOUNT LOCK) y, tras comprobar que no puede conectarse,
-- se elimina (DROP USER).
-- Bloquear antes de borrar permite, si hay un error o una
-- revisión pendiente, reactivar la cuenta sin perderla, y
-- corta el acceso de inmediato mientras se decide.
-- ------------------------------------------------------------

-- Permisos antes de la baja
SHOW GRANTS FOR 'hugo.moreno'@'10.0.1.50';

-- 1) Bloquear la cuenta: ya no puede iniciar sesión,
--    pero la cuenta y sus permisos siguen existiendo.
ALTER USER 'hugo.moreno'@'10.0.1.50' ACCOUNT LOCK;

SELECT user, host, account_locked
FROM mysql.user
WHERE user = 'hugo.moreno';

-- Comprobación: intentar conectarse como hugo.moreno debe
-- fallar (capturar el error, sin mostrar la contraseña).

-- 2) Eliminar la cuenta definitivamente.
DROP USER 'hugo.moreno'@'10.0.1.50';

-- Comprobación: la cuenta ya no existe.
SELECT user, host, account_locked
FROM mysql.user
WHERE user NOT IN ('mysql.sys', 'mysql.session', 'mysql.infoschema',
                   'rdsadmin', 'rdsrepladmin')
ORDER BY user, host;

-- ------------------------------------------------------------
-- Comprobación final de seguridad (Tarea 5, parte de cuentas)
-- ------------------------------------------------------------

-- Ningún usuario de la empresa tiene ALL PRIVILEGES ni
-- WITH GRANT OPTION, y ninguna cuenta de persona usa host '%'.
SHOW GRANTS FOR 'marta.vidal'@'10.0.1.50';
SHOW GRANTS FOR 'elena.torres'@'10.0.1.50';
SHOW GRANTS FOR 'pablo.navarro'@'10.0.1.50';
SHOW GRANTS FOR 'lucia.martin'@'10.0.1.50';
SHOW GRANTS FOR 'alvaro.campos'@'10.0.1.50';
