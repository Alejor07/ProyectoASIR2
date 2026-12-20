-- ============================================================
-- ASGBD · Tarea 3: vistas por función y permisos sobre ellas
-- Ejecutar DESPUÉS de 02_roles_y_usuarios.sql, con el usuario
-- maestro (será el DEFINER de las vistas).
--
-- Tipos de vista que se cubren:
--   a) Oculta columnas sensibles: v_empleados_contacto,
--      v_clientes_sin_iban
--   b) Combina tablas con JOIN:  v_proyectos_detalle
--   c) Resume con GROUP BY:      v_resumen_departamentos,
--      v_resumen_proyectos_estado, v_importe_por_cliente
--   d) Filtra filas según quién se conecta (nivel avanzado):
--      v_mis_clientes, v_proyectos_mis_clientes,
--      v_importe_mis_clientes, v_mis_proyectos
-- Y una vista sensible solo para Administración: v_nominas.
--
-- SQL SECURITY DEFINER: la vista se ejecuta con los permisos de
-- quien la creó (el usuario maestro), no con los de quien la
-- consulta. Por eso un usuario puede leer la vista sin tener
-- ningún permiso sobre las tablas originales.
-- ============================================================

USE novatech;

-- ------------------------------------------------------------
-- a1) Empleados sin datos sensibles (sin DNI, salario ni IBAN)
--     La usan Comercial y Técnico para saber a quién acudir.
-- ------------------------------------------------------------
CREATE OR REPLACE
    SQL SECURITY DEFINER
    VIEW v_empleados_contacto AS
SELECT e.id_empleado,
       e.nombre,
       e.apellidos,
       e.email_corporativo,
       e.telefono,
       e.puesto,
       d.nombre AS departamento
FROM empleado e
JOIN departamento d ON d.id_departamento = e.id_departamento;

-- ------------------------------------------------------------
-- a2) Clientes sin IBAN
--     Solo la usa Administración, que gestiona la cartera
--     completa sin necesidad de ver los IBAN. Comercial ve
--     únicamente sus clientes, con v_mis_clientes.
-- ------------------------------------------------------------
CREATE OR REPLACE
    SQL SECURITY DEFINER
    VIEW v_clientes_sin_iban AS
SELECT c.id_cliente,
       c.nombre_razon_social,
       c.nif_cif,
       c.email,
       c.telefono,
       c.direccion,
       c.forma_pago,
       c.fecha_alta,
       CONCAT(e.nombre, ' ', e.apellidos) AS empleado_atencion
FROM cliente c
JOIN empleado e ON e.id_empleado = c.id_empleado_atencion;

-- ------------------------------------------------------------
-- b) Proyectos con su cliente, responsable y departamento
--    Solo la usan Administración y Dirección, que necesitan
--    la visión completa. Comercial y Técnico ven únicamente
--    lo suyo, con las vistas filtradas por CURRENT_USER().
-- ------------------------------------------------------------
CREATE OR REPLACE
    SQL SECURITY DEFINER
    VIEW v_proyectos_detalle AS
SELECT p.id_proyecto,
       p.nombre AS proyecto,
       c.nombre_razon_social AS cliente,
       CONCAT(e.nombre, ' ', e.apellidos) AS responsable,
       d.nombre AS departamento,
       p.fecha_inicio,
       p.fecha_fin_prevista,
       p.importe,
       p.estado
FROM proyecto p
JOIN cliente c      ON c.id_cliente = p.id_cliente
JOIN empleado e     ON e.id_empleado = p.id_empleado_responsable
JOIN departamento d ON d.id_departamento = e.id_departamento;

-- ------------------------------------------------------------
-- Vista sensible: nóminas (salario e IBAN)
-- Solo Administración la necesita para pagar las nóminas;
-- ningún otro rol puede verla.
-- ------------------------------------------------------------
CREATE OR REPLACE
    SQL SECURITY DEFINER
    VIEW v_nominas AS
SELECT e.id_empleado,
       e.nombre,
       e.apellidos,
       e.dni_nie,
       e.puesto,
       d.nombre AS departamento,
       e.fecha_alta,
       TIMESTAMPDIFF(YEAR, e.fecha_alta, CURDATE()) AS antiguedad_anios,
       e.salario_mensual,
       e.iban_nomina
FROM empleado e
JOIN departamento d ON d.id_departamento = e.id_departamento;

-- ------------------------------------------------------------
-- c1) Resumen por departamento (sin datos personales)
--     La usa Dirección: plantilla y coste salarial agregado.
-- ------------------------------------------------------------
CREATE OR REPLACE
    SQL SECURITY DEFINER
    VIEW v_resumen_departamentos AS
SELECT d.nombre AS departamento,
       COUNT(e.id_empleado) AS num_empleados,
       ROUND(AVG(e.salario_mensual), 2) AS salario_mensual_medio,
       SUM(e.salario_mensual) AS coste_salarial_mensual
FROM departamento d
LEFT JOIN empleado e ON e.id_departamento = d.id_departamento
GROUP BY d.id_departamento, d.nombre;

-- ------------------------------------------------------------
-- c2) Resumen de proyectos por estado
--     La usa Dirección para ver la carga de trabajo e importes.
-- ------------------------------------------------------------
CREATE OR REPLACE
    SQL SECURITY DEFINER
    VIEW v_resumen_proyectos_estado AS
SELECT estado,
       COUNT(*) AS num_proyectos,
       SUM(importe) AS importe_total
FROM proyecto
GROUP BY estado;

-- ------------------------------------------------------------
-- c3) Importe total de proyectos por cliente
--     Solo la usa Dirección, sin ver datos bancarios.
--     Comercial tiene la versión filtrada a sus clientes:
--     v_importe_mis_clientes.
-- ------------------------------------------------------------
CREATE OR REPLACE
    SQL SECURITY DEFINER
    VIEW v_importe_por_cliente AS
SELECT c.nombre_razon_social AS cliente,
       COUNT(p.id_proyecto) AS num_proyectos,
       COALESCE(SUM(p.importe), 0) AS importe_total
FROM cliente c
LEFT JOIN proyecto p ON p.id_cliente = c.id_cliente
GROUP BY c.id_cliente, c.nombre_razon_social;

-- ------------------------------------------------------------
-- d1) Nivel avanzado: cada comercial ve SOLO sus clientes.
--     Se compara el nombre de usuario de la conexión
--     (CURRENT_USER) con la parte local del email corporativo
--     del empleado que atiende al cliente.
-- ------------------------------------------------------------
CREATE OR REPLACE
    SQL SECURITY DEFINER
    VIEW v_mis_clientes AS
SELECT c.id_cliente,
       c.nombre_razon_social,
       c.nif_cif,
       c.email,
       c.telefono,
       c.direccion,
       c.forma_pago,
       c.fecha_alta
FROM cliente c
JOIN empleado e ON e.id_empleado = c.id_empleado_atencion
WHERE SUBSTRING_INDEX(CURRENT_USER(), '@', 1)
    = SUBSTRING_INDEX(e.email_corporativo, '@', 1);

-- ------------------------------------------------------------
-- d2) Nivel avanzado: proyectos de los clientes de cada
--     comercial, solo los suyos.
-- ------------------------------------------------------------
CREATE OR REPLACE
    SQL SECURITY DEFINER
    VIEW v_proyectos_mis_clientes AS
SELECT p.id_proyecto,
       p.nombre AS proyecto,
       c.nombre_razon_social AS cliente,
       CONCAT(r.nombre, ' ', r.apellidos) AS responsable,
       p.fecha_inicio,
       p.fecha_fin_prevista,
       p.importe,
       p.estado
FROM proyecto p
JOIN cliente c  ON c.id_cliente = p.id_cliente
JOIN empleado a ON a.id_empleado = c.id_empleado_atencion
JOIN empleado r ON r.id_empleado = p.id_empleado_responsable
WHERE SUBSTRING_INDEX(CURRENT_USER(), '@', 1)
    = SUBSTRING_INDEX(a.email_corporativo, '@', 1);

-- ------------------------------------------------------------
-- d3) Nivel avanzado: importe por cliente, solo de los
--     clientes de cada comercial.
-- ------------------------------------------------------------
CREATE OR REPLACE
    SQL SECURITY DEFINER
    VIEW v_importe_mis_clientes AS
SELECT c.nombre_razon_social AS cliente,
       COUNT(p.id_proyecto) AS num_proyectos,
       COALESCE(SUM(p.importe), 0) AS importe_total
FROM cliente c
JOIN empleado a ON a.id_empleado = c.id_empleado_atencion
LEFT JOIN proyecto p ON p.id_cliente = c.id_cliente
WHERE SUBSTRING_INDEX(CURRENT_USER(), '@', 1)
    = SUBSTRING_INDEX(a.email_corporativo, '@', 1)
GROUP BY c.id_cliente, c.nombre_razon_social;

-- ------------------------------------------------------------
-- d4) Nivel avanzado: cada técnico ve SOLO sus proyectos.
-- ------------------------------------------------------------
CREATE OR REPLACE
    SQL SECURITY DEFINER
    VIEW v_mis_proyectos AS
SELECT p.id_proyecto,
       p.nombre AS proyecto,
       c.nombre_razon_social AS cliente,
       p.fecha_inicio,
       p.fecha_fin_prevista,
       p.estado,
       p.descripcion
FROM proyecto p
JOIN cliente c  ON c.id_cliente = p.id_cliente
JOIN empleado e ON e.id_empleado = p.id_empleado_responsable
WHERE SUBSTRING_INDEX(CURRENT_USER(), '@', 1)
    = SUBSTRING_INDEX(e.email_corporativo, '@', 1);

-- ------------------------------------------------------------
-- Permisos de lectura: SELECT solo sobre las vistas de cada
-- función. Nadie recibe SELECT de datos sobre las tablas
-- originales (solo sobre la columna identificador de las que
-- actualiza, concedido en el script 02).
-- ------------------------------------------------------------

-- Administración
GRANT SELECT ON novatech.v_nominas                  TO 'rol_administracion';
GRANT SELECT ON novatech.v_empleados_contacto       TO 'rol_administracion';
GRANT SELECT ON novatech.v_clientes_sin_iban        TO 'rol_administracion';
GRANT SELECT ON novatech.v_proyectos_detalle        TO 'rol_administracion';
GRANT SELECT ON novatech.v_resumen_departamentos    TO 'rol_administracion';

-- Comercial (solo sus clientes y los proyectos de esos clientes)
GRANT SELECT ON novatech.v_mis_clientes             TO 'rol_comercial';
GRANT SELECT ON novatech.v_proyectos_mis_clientes   TO 'rol_comercial';
GRANT SELECT ON novatech.v_importe_mis_clientes     TO 'rol_comercial';
GRANT SELECT ON novatech.v_empleados_contacto       TO 'rol_comercial';

-- Técnico (solo sus proyectos)
GRANT SELECT ON novatech.v_mis_proyectos            TO 'rol_tecnico';
GRANT SELECT ON novatech.v_empleados_contacto       TO 'rol_tecnico';

-- Dirección (solo resúmenes y detalle de proyectos, sin datos
-- personales ni bancarios)
GRANT SELECT ON novatech.v_resumen_departamentos    TO 'rol_direccion';
GRANT SELECT ON novatech.v_resumen_proyectos_estado TO 'rol_direccion';
GRANT SELECT ON novatech.v_importe_por_cliente      TO 'rol_direccion';
GRANT SELECT ON novatech.v_proyectos_detalle        TO 'rol_direccion';

-- ------------------------------------------------------------
-- Comprobación (con el usuario maestro)
-- ------------------------------------------------------------
SHOW FULL TABLES IN novatech WHERE TABLE_TYPE LIKE 'VIEW';
SHOW GRANTS FOR 'rol_administracion';
SHOW GRANTS FOR 'rol_comercial';
SHOW GRANTS FOR 'rol_tecnico';
SHOW GRANTS FOR 'rol_direccion';

-- Pruebas a hacer conectado como cada usuario (capturar):
--   SELECT CURRENT_USER(), CURRENT_ROLE();
--   SELECT * FROM novatech.v_mis_clientes;      -- como comercial
--   SELECT * FROM novatech.v_proyectos_mis_clientes; -- como comercial
--   SELECT * FROM novatech.v_mis_proyectos;     -- como técnico
--   SELECT * FROM novatech.empleado;            -- debe dar ERROR
--   SELECT * FROM novatech.cliente;             -- debe dar ERROR
--   SELECT * FROM novatech.proyecto;            -- debe dar ERROR
--   SELECT * FROM novatech.v_nominas;           -- solo administración
--   SELECT * FROM novatech.v_proyectos_detalle; -- solo administración
--                                               -- y dirección
