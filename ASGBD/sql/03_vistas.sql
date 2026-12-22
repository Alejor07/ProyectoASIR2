-- ============================================================
-- ASGBD · Tarea 3: vistas por función y permisos sobre ellas
-- Ejecutar DESPUÉS de 02_roles_y_usuarios.sql, con el usuario
-- maestro (será el DEFINER de las vistas).
--
-- Tipos de vista que se cubren:
--   a) Ocultan columnas sensibles: v_usuarios_publico (sin email
--      ni password_hash) y v_usuarios_soporte (con email, sin
--      password_hash).
--   b) Combinan tablas con JOIN: v_calificaciones_publicas y
--      v_reportes_detalle.
--   c) Resumen con GROUP BY: v_ranking_obras,
--      v_resumen_usuarios_plan, v_resumen_calificaciones_estado
--      y v_resumen_reportes_estado.
--   d) Filtran filas según quién se conecta (nivel avanzado):
--      v_mis_reportes (cada moderador ve solo sus reportes).
--
-- Nota sobre la API de música: las vistas operan con id_obra_api
-- y tipo_obra; los metadatos musicales (título, artista, portada)
-- los resuelve la aplicación consultando la API externa.
--
-- SQL SECURITY DEFINER: la vista se ejecuta con los permisos de
-- quien la creó (el usuario maestro), no con los de quien la
-- consulta. Por eso un usuario puede leer la vista sin tener
-- ningún permiso de lectura sobre las tablas originales.
-- (Por ese mismo motivo, en v_mis_reportes se usa USER() y no
-- CURRENT_USER(): dentro de una vista DEFINER, CURRENT_USER()
-- devuelve al creador de la vista, mientras que USER() devuelve
-- la cuenta autenticada que realiza la consulta.)
-- ============================================================

USE ryenyt;

-- ------------------------------------------------------------
-- a1) Usuarios sin datos sensibles (sin email ni password_hash)
--     La usan Administración y Moderación para identificar
--     cuentas por su nombre de usuario.
-- ------------------------------------------------------------
CREATE OR REPLACE
    SQL SECURITY DEFINER
    VIEW v_usuarios_publico AS
SELECT u.id_usuario,
       u.nombre_usuario,
       u.fecha_alta,
       u.plan,
       u.genero_favorito,
       u.estado
FROM usuario u;

-- ------------------------------------------------------------
-- a2) Usuarios para atención y soporte (con email, NUNCA
--     password_hash). Solo Administración y Soporte.
-- ------------------------------------------------------------
CREATE OR REPLACE
    SQL SECURITY DEFINER
    VIEW v_usuarios_soporte AS
SELECT u.id_usuario,
       u.nombre_usuario,
       u.email,
       u.fecha_alta,
       u.plan,
       u.genero_favorito,
       u.estado
FROM usuario u;

-- ------------------------------------------------------------
-- b1) Calificaciones publicadas con el nombre de usuario del
--     autor (sin email ni password_hash).
-- ------------------------------------------------------------
CREATE OR REPLACE
    SQL SECURITY DEFINER
    VIEW v_calificaciones_publicas AS
SELECT c.id_calificacion,
       c.id_obra_api,
       c.tipo_obra,
       u.nombre_usuario,
       c.puntuacion,
       c.resena,
       c.fecha_calificacion
FROM calificacion c
JOIN usuario u ON u.id_usuario = c.id_usuario
WHERE c.estado_moderacion = 'Publicada';

-- ------------------------------------------------------------
-- b2) Detalle completo de reportes (JOIN de reporte,
--     calificacion y dos referencias a usuario: autor y
--     reportante, sin email ni password_hash). Solo Admin.
-- ------------------------------------------------------------
CREATE OR REPLACE
    SQL SECURITY DEFINER
    VIEW v_reportes_detalle AS
SELECT r.id_reporte,
       r.id_calificacion,
       c.id_obra_api,
       c.tipo_obra,
       ua.nombre_usuario AS autor_resena,
       ur.nombre_usuario AS usuario_reporta,
       c.puntuacion,
       c.resena,
       c.estado_moderacion,
       r.motivo,
       r.detalle,
       r.fecha_reporte,
       r.estado AS estado_reporte,
       r.moderador_asignado
FROM reporte r
JOIN calificacion c ON c.id_calificacion = r.id_calificacion
JOIN usuario ua     ON ua.id_usuario = c.id_usuario
JOIN usuario ur     ON ur.id_usuario = r.id_usuario_reporta;

-- ------------------------------------------------------------
-- c1) Ranking agregado de obras (GROUP BY id_obra_api, tipo_obra)
--     Solo cuenta calificaciones en estado Publicada.
-- ------------------------------------------------------------
CREATE OR REPLACE
    SQL SECURITY DEFINER
    VIEW v_ranking_obras AS
SELECT c.id_obra_api,
       c.tipo_obra,
       COUNT(*)                  AS num_calificaciones,
       ROUND(AVG(c.puntuacion), 2) AS nota_media,
       MIN(c.puntuacion)         AS nota_minima,
       MAX(c.puntuacion)         AS nota_maxima
FROM calificacion c
WHERE c.estado_moderacion = 'Publicada'
GROUP BY c.id_obra_api, c.tipo_obra;

-- ------------------------------------------------------------
-- c2) Resumen de usuarios por plan y estado (sin datos personales)
-- ------------------------------------------------------------
CREATE OR REPLACE
    SQL SECURITY DEFINER
    VIEW v_resumen_usuarios_plan AS
SELECT u.plan,
       u.estado,
       COUNT(*) AS num_usuarios
FROM usuario u
GROUP BY u.plan, u.estado;

-- ------------------------------------------------------------
-- c3) Resumen de calificaciones por estado de moderación
-- ------------------------------------------------------------
CREATE OR REPLACE
    SQL SECURITY DEFINER
    VIEW v_resumen_calificaciones_estado AS
SELECT c.estado_moderacion,
       COUNT(*)                    AS num_calificaciones,
       ROUND(AVG(c.puntuacion), 2) AS nota_media
FROM calificacion c
GROUP BY c.estado_moderacion;

-- ------------------------------------------------------------
-- c4) Resumen de reportes por estado y motivo
-- ------------------------------------------------------------
CREATE OR REPLACE
    SQL SECURITY DEFINER
    VIEW v_resumen_reportes_estado AS
SELECT r.estado,
       r.motivo,
       COUNT(*) AS num_reportes
FROM reporte r
GROUP BY r.estado, r.motivo;

-- ------------------------------------------------------------
-- d) Nivel avanzado: cada moderador ve SOLO los reportes que
--    tiene asignados. Se compara el nombre de usuario de la
--    conexión autenticada (USER()) con reporte.moderador_asignado,
--    sin necesidad de una tabla de empleados.
--    Nota: dentro de una vista SQL SECURITY DEFINER se usa
--    USER() porque CURRENT_USER() devolvería al DEFINER.
-- ------------------------------------------------------------
CREATE OR REPLACE
    SQL SECURITY DEFINER
    VIEW v_mis_reportes AS
SELECT r.id_reporte,
       r.id_calificacion,
       c.id_obra_api,
       c.tipo_obra,
       ua.nombre_usuario AS autor_resena,
       ur.nombre_usuario AS usuario_reporta,
       c.puntuacion,
       c.resena,
       c.estado_moderacion,
       r.motivo,
       r.detalle,
       r.fecha_reporte,
       r.estado AS estado_reporte
FROM reporte r
JOIN calificacion c ON c.id_calificacion = r.id_calificacion
JOIN usuario ua     ON ua.id_usuario = c.id_usuario
JOIN usuario ur     ON ur.id_usuario = r.id_usuario_reporta
WHERE r.moderador_asignado = SUBSTRING_INDEX(USER(), '@', 1);

-- ------------------------------------------------------------
-- Permisos de lectura: SELECT solo sobre las vistas de cada
-- función. Nadie recibe SELECT de datos sobre las tablas
-- originales (solo sobre la columna identificador de las que
-- actualiza, concedido en el script 02).
-- ------------------------------------------------------------

-- Administración
GRANT SELECT ON ryenyt.v_usuarios_publico              TO 'rol_administracion';
GRANT SELECT ON ryenyt.v_usuarios_soporte              TO 'rol_administracion';
GRANT SELECT ON ryenyt.v_calificaciones_publicas       TO 'rol_administracion';
GRANT SELECT ON ryenyt.v_reportes_detalle              TO 'rol_administracion';
GRANT SELECT ON ryenyt.v_ranking_obras                 TO 'rol_administracion';
GRANT SELECT ON ryenyt.v_resumen_usuarios_plan         TO 'rol_administracion';
GRANT SELECT ON ryenyt.v_resumen_calificaciones_estado TO 'rol_administracion';
GRANT SELECT ON ryenyt.v_resumen_reportes_estado       TO 'rol_administracion';

-- Soporte (cuentas de usuario sin password_hash y estadísticas básicas)
GRANT SELECT ON ryenyt.v_usuarios_soporte              TO 'rol_soporte';
GRANT SELECT ON ryenyt.v_calificaciones_publicas       TO 'rol_soporte';
GRANT SELECT ON ryenyt.v_ranking_obras                 TO 'rol_soporte';
GRANT SELECT ON ryenyt.v_resumen_usuarios_plan         TO 'rol_soporte';

-- Moderación (solo sus reportes asignados, calificaciones públicas y resúmenes)
GRANT SELECT ON ryenyt.v_mis_reportes                  TO 'rol_moderacion';
GRANT SELECT ON ryenyt.v_usuarios_publico              TO 'rol_moderacion';
GRANT SELECT ON ryenyt.v_calificaciones_publicas       TO 'rol_moderacion';
GRANT SELECT ON ryenyt.v_resumen_calificaciones_estado TO 'rol_moderacion';
GRANT SELECT ON ryenyt.v_resumen_reportes_estado       TO 'rol_moderacion';

-- Analítica (solo resúmenes agregados, sin datos personales individuales)
GRANT SELECT ON ryenyt.v_ranking_obras                 TO 'rol_analitica';
GRANT SELECT ON ryenyt.v_resumen_usuarios_plan         TO 'rol_analitica';
GRANT SELECT ON ryenyt.v_resumen_calificaciones_estado TO 'rol_analitica';
GRANT SELECT ON ryenyt.v_resumen_reportes_estado       TO 'rol_analitica';

-- ------------------------------------------------------------
-- Comprobación (con el usuario maestro)
-- ------------------------------------------------------------
SHOW FULL TABLES IN ryenyt WHERE TABLE_TYPE LIKE 'VIEW';
SHOW GRANTS FOR 'rol_administracion';
SHOW GRANTS FOR 'rol_soporte';
SHOW GRANTS FOR 'rol_moderacion';
SHOW GRANTS FOR 'rol_analitica';

-- Pruebas a hacer conectado como cada usuario (capturar):
--   SELECT CURRENT_USER(), CURRENT_ROLE();
--   SELECT * FROM ryenyt.usuario;                  -- debe dar ERROR
--   SELECT * FROM ryenyt.calificacion;             -- debe dar ERROR
--   SELECT * FROM ryenyt.reporte;                  -- debe dar ERROR
--   SELECT * FROM ryenyt.v_usuarios_soporte;       -- solo admin y soporte
--   SELECT * FROM ryenyt.v_reportes_detalle;       -- solo admin
--   SELECT * FROM ryenyt.v_mis_reportes;           -- solo moderación (cada uno los suyos)
--   SELECT * FROM ryenyt.v_ranking_obras;          -- analítica, admin y soporte
