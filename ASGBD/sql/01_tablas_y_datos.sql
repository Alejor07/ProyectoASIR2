-- ============================================================
-- ASGBD · Tarea 1: estructura e inserción de datos
-- Base de datos: RyeNyt (aplicación de calificación de música)
-- Script completo y reejecutable desde cero para MySQL 8 (AWS RDS).
--
-- Alcance:
--   * Los datos del catálogo musical (título, artista, género, portada,
--     año, etc.) se consultan a través de una API externa de música,
--     por lo que NO se duplican en MySQL: solo se guarda el identificador
--     externo (id_obra_api) y el tipo de obra.
--   * Minimización de datos: NO se almacenan empleados, nóminas,
--     departamentos, DNI, teléfonos, direcciones ni IBAN.
--   * Los 15 usuarios coinciden con SAD/datos/clientes_ficticios.csv.
--   * Todos los datos y hashes son ficticios (no hay contraseñas reales).
--
-- OJO: al reejecutarlo se borra y se recrea la base de datos «ryenyt».
-- ============================================================

DROP DATABASE IF EXISTS ryenyt;
CREATE DATABASE ryenyt
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;
USE ryenyt;

-- ------------------------------------------------------------
-- Tabla: usuario
-- Cuentas de la aplicación de calificación de música.
-- Solo incluye datos mínimos: nombre_usuario (visible), email
-- (acceso y avisos, oculto en vistas públicas) y password_hash
-- (nunca en claro ni expuesto en ninguna vista).
-- ------------------------------------------------------------
CREATE TABLE usuario (
    id_usuario       INT UNSIGNED AUTO_INCREMENT,
    nombre_usuario   VARCHAR(50)  NOT NULL,
    email            VARCHAR(120) NOT NULL,
    password_hash    VARCHAR(255) NOT NULL
        COMMENT 'Hash ficticio simulado; nunca almacenar contraseñas en claro',
    fecha_alta       DATE         NOT NULL,
    plan             ENUM('gratuito', 'premium')
                                  NOT NULL DEFAULT 'gratuito',
    genero_favorito  VARCHAR(60)  NULL,
    estado           ENUM('activo', 'suspendido', 'baja')
                                  NOT NULL DEFAULT 'activo',
    CONSTRAINT pk_usuario PRIMARY KEY (id_usuario),
    CONSTRAINT uq_usuario_nombre UNIQUE (nombre_usuario),
    CONSTRAINT uq_usuario_email UNIQUE (email),
    CONSTRAINT chk_usuario_nombre_len CHECK (CHAR_LENGTH(nombre_usuario) >= 3)
) ENGINE = InnoDB
  DEFAULT CHARACTER SET = utf8mb4
  COLLATE = utf8mb4_unicode_ci;

-- ------------------------------------------------------------
-- Tabla: calificacion
-- Puntuaciones y reseñas hechas por los usuarios sobre obras
-- consultadas en la API externa de música (sin duplicar metadatos
-- del catálogo en MySQL).
-- ------------------------------------------------------------
CREATE TABLE calificacion (
    id_calificacion     INT UNSIGNED AUTO_INCREMENT,
    id_usuario          INT UNSIGNED NOT NULL,
    id_obra_api         VARCHAR(64)  NOT NULL
        COMMENT 'Identificador externo de la obra en la API musical',
    tipo_obra           ENUM('Álbum', 'Canción', 'EP', 'Directo')
                                     NOT NULL,
    puntuacion          DECIMAL(3,1) NOT NULL
        COMMENT 'Puntuación de 0.0 a 10.0',
    resena              VARCHAR(500) NULL,
    fecha_calificacion  DATE         NOT NULL,
    estado_moderacion   ENUM('Pendiente', 'Publicada', 'Oculta')
                                     NOT NULL DEFAULT 'Publicada',
    CONSTRAINT pk_calificacion PRIMARY KEY (id_calificacion),
    CONSTRAINT uq_calificacion_usuario_obra
        UNIQUE (id_usuario, id_obra_api, tipo_obra),
    CONSTRAINT chk_calificacion_puntuacion
        CHECK (puntuacion BETWEEN 0 AND 10),
    CONSTRAINT fk_calificacion_usuario
        FOREIGN KEY (id_usuario)
        REFERENCES usuario (id_usuario)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
) ENGINE = InnoDB
  DEFAULT CHARACTER SET = utf8mb4
  COLLATE = utf8mb4_unicode_ci;

-- ------------------------------------------------------------
-- Tabla: reporte
-- Denuncias de reseñas o calificaciones sospechosas (spam,
-- calificaciones falsas, contenido ofensivo).
-- moderador_asignado guarda el nombre de usuario de MySQL del
-- moderador encargado, para filtrar filas con CURRENT_USER()
-- sin necesidad de una tabla de empleados.
-- ------------------------------------------------------------
CREATE TABLE reporte (
    id_reporte          INT UNSIGNED AUTO_INCREMENT,
    id_calificacion     INT UNSIGNED NOT NULL,
    id_usuario_reporta  INT UNSIGNED NOT NULL,
    motivo              ENUM('Spam', 'Calificación falsa',
                             'Contenido ofensivo', 'Otro')
                                     NOT NULL,
    detalle             VARCHAR(255) NULL,
    fecha_reporte       DATE         NOT NULL,
    estado              ENUM('Pendiente', 'En revisión',
                             'Resuelto', 'Descartado')
                                     NOT NULL DEFAULT 'Pendiente',
    moderador_asignado  VARCHAR(60)  NULL
        COMMENT 'Usuario MySQL responsable de revisar el reporte',
    CONSTRAINT pk_reporte PRIMARY KEY (id_reporte),
    CONSTRAINT fk_reporte_calificacion
        FOREIGN KEY (id_calificacion)
        REFERENCES calificacion (id_calificacion)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,
    CONSTRAINT fk_reporte_usuario
        FOREIGN KEY (id_usuario_reporta)
        REFERENCES usuario (id_usuario)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
) ENGINE = InnoDB
  DEFAULT CHARACTER SET = utf8mb4
  COLLATE = utf8mb4_unicode_ci;

-- ------------------------------------------------------------
-- Datos ficticios: usuarios (15 registros)
-- Mismos 15 usuarios que en SAD/datos/clientes_ficticios.csv.
-- ------------------------------------------------------------
INSERT INTO usuario
    (id_usuario, nombre_usuario, email, password_hash, fecha_alta,
     plan, genero_favorito, estado)
VALUES
    (1,  'ritmo_libre',   'usuario01@ejemplo.es', 'sim_hash_no_real_u01', '2025-01-14', 'gratuito', 'rock',        'activo'),
    (2,  'vinilo_azul',   'usuario02@ejemplo.es', 'sim_hash_no_real_u02', '2025-02-03', 'premium',  'jazz',        'activo'),
    (3,  'nota_alta',     'usuario03@ejemplo.es', 'sim_hash_no_real_u03', '2025-02-21', 'gratuito', 'pop',         'activo'),
    (4,  'bajo_profundo', 'usuario04@ejemplo.es', 'sim_hash_no_real_u04', '2025-03-08', 'gratuito', 'electrónica', 'activo'),
    (5,  'coro_infinito', 'usuario05@ejemplo.es', 'sim_hash_no_real_u05', '2025-03-27', 'premium',  'clásica',     'activo'),
    (6,  'tempo_justo',   'usuario06@ejemplo.es', 'sim_hash_no_real_u06', '2025-04-11', 'gratuito', 'indie',       'activo'),
    (7,  'arpegio',       'usuario07@ejemplo.es', 'sim_hash_no_real_u07', '2025-05-02', 'premium',  'folk',        'activo'),
    (8,  'distorsion',    'usuario08@ejemplo.es', 'sim_hash_no_real_u08', '2025-05-19', 'gratuito', 'metal',       'suspendido'),
    (9,  'melodia_sur',   'usuario09@ejemplo.es', 'sim_hash_no_real_u09', '2025-06-06', 'gratuito', 'flamenco',    'activo'),
    (10, 'beat_casero',   'usuario10@ejemplo.es', 'sim_hash_no_real_u10', '2025-06-24', 'premium',  'hip hop',     'activo'),
    (11, 'saxo_nocturno', 'usuario11@ejemplo.es', 'sim_hash_no_real_u11', '2025-07-15', 'gratuito', 'jazz',        'activo'),
    (12, 'estribillo',    'usuario12@ejemplo.es', 'sim_hash_no_real_u12', '2025-08-01', 'gratuito', 'pop',         'baja'),
    (13, 'sinfonia_9',    'usuario13@ejemplo.es', 'sim_hash_no_real_u13', '2025-09-10', 'premium',  'clásica',     'activo'),
    (14, 'riff_eterno',   'usuario14@ejemplo.es', 'sim_hash_no_real_u14', '2025-10-05', 'gratuito', 'rock',        'activo'),
    (15, 'onda_sonora',   'usuario15@ejemplo.es', 'sim_hash_no_real_u15', '2025-11-18', 'premium',  'electrónica', 'activo');

-- ------------------------------------------------------------
-- Datos ficticios: calificaciones (20 registros)
-- Los códigos api-* representan identificadores externos devueltos
-- por la API de música. Varios usuarios puntúan las mismas obras
-- para que las vistas de ranking (GROUP BY) muestren medias reales.
-- ------------------------------------------------------------
INSERT INTO calificacion
    (id_calificacion, id_usuario, id_obra_api, tipo_obra, puntuacion,
     resena, fecha_calificacion, estado_moderacion)
VALUES
    (1,  1,  'api-alb-0001', 'Álbum',   8.5, 'Guitarras muy cuidadas y gran producción de principio a fin.', '2026-01-20', 'Publicada'),
    (2,  6,  'api-alb-0001', 'Álbum',   9.0, 'Se ha convertido en uno de mis discos favoritos del año.', '2026-01-24', 'Publicada'),
    (3,  14, 'api-alb-0001', 'Álbum',   8.0, 'Buen arranque; el tramo central baja un poco el ritmo.', '2026-02-02', 'Publicada'),
    (4,  2,  'api-alb-0002', 'Álbum',   9.5, 'Directo de jazz sobresaliente, sonido muy limpio.', '2026-02-11', 'Publicada'),
    (5,  11, 'api-alb-0002', 'Álbum',   8.8, 'Los solos de saxo del tercer corte son memorables.', '2026-02-15', 'Publicada'),
    (6,  3,  'api-trk-0003', 'Canción', 7.5, 'Estribillo pegadizo para escuchar en bucle.', '2026-03-01', 'Publicada'),
    (7,  12, 'api-trk-0003', 'Canción', 7.0, 'Correcta, aunque recuerda demasiado a su anterior sencillo.', '2026-03-05', 'Publicada'),
    (8,  4,  'api-ep-0004',  'EP',      8.2, 'Cuatro cortes electrónicos con buena progresión rítmica.', '2026-03-19', 'Publicada'),
    (9,  15, 'api-ep-0004',  'EP',      8.6, 'Mezcla muy potente pensada para club.', '2026-03-22', 'Publicada'),
    (10, 5,  'api-dir-0005', 'Directo', 9.2, 'Interpretación impecable de la orquesta.', '2026-04-08', 'Publicada'),
    (11, 13, 'api-dir-0005', 'Directo', 9.4, 'Dinámica excelente y gran grabación en vivo.', '2026-04-12', 'Publicada'),
    (12, 7,  'api-alb-0006', 'Álbum',   8.7, 'Folk acústico íntimo y muy honesto.', '2026-05-03', 'Publicada'),
    (13, 9,  'api-alb-0006', 'Álbum',   8.3, 'Arreglos sencillos que dejan respirar la voz.', '2026-05-10', 'Publicada'),
    (14, 10, 'api-trk-0007', 'Canción', 7.8, 'Base de hip hop con sample muy original.', '2026-06-14', 'Publicada'),
    (15, 8,  'api-trk-0007', 'Canción', 0.5, 'Visita mi web para comprar entradas baratas!!!', '2026-06-16', 'Oculta'),
    (16, 1,  'api-alb-0008', 'Álbum',   7.9, 'Segundo trabajo sólido, más oscuro que el debut.', '2026-07-02', 'Publicada'),
    (17, 14, 'api-alb-0008', 'Álbum',   1.0, 'Basura total, todo el mundo debería poner un 0.', '2026-07-09', 'Pendiente'),
    (18, 2,  'api-trk-0009', 'Canción', 8.1, 'Balada minimalista con final sorprendente.', '2026-08-21', 'Publicada'),
    (19, 10, 'api-ep-0010',  'EP',      9.0, 'Buen equilibrio entre melodía y percusión.', '2026-09-11', 'Publicada'),
    (20, 4,  'api-ep-0010',  'EP',      6.5, 'Bien producido, aunque algo corto.', '2026-10-04', 'Pendiente');

-- ------------------------------------------------------------
-- Datos ficticios: reportes (8 registros)
-- Algunos asignados a lucia.martin y hugo.moreno; el reporte 8
-- queda sin asignar (NULL) para asignarlo a pablo.navarro en
-- 04_cambios_y_bajas.sql tras su cambio de rol.
-- ------------------------------------------------------------
INSERT INTO reporte
    (id_reporte, id_calificacion, id_usuario_reporta, motivo, detalle,
     fecha_reporte, estado, moderador_asignado)
VALUES
    (1, 15, 10, 'Spam',               'Enlace promocional ajeno a la reseña musical', '2026-06-17', 'Resuelto',    'lucia.martin'),
    (2, 17, 1,  'Contenido ofensivo', 'Comentario despectivo que incita a puntuar con 0', '2026-07-10', 'En revisión', 'lucia.martin'),
    (3, 17, 6,  'Calificación falsa', 'Posible campaña de review bombing sobre el álbum', '2026-07-11', 'Pendiente',   'lucia.martin'),
    (4, 20, 10, 'Otro',               'La reseña parece generada automáticamente sin contexto', '2026-10-06', 'Pendiente', 'hugo.moreno'),
    (5, 7,  3,  'Calificación falsa', 'Se sospecha puntuación coordinada', '2026-03-07', 'Descartado',  'hugo.moreno'),
    (6, 15, 14, 'Spam',               'Mismo texto repetido en otros foros', '2026-06-18', 'Resuelto',    'hugo.moreno'),
    (7, 3,  6,  'Otro',               'Discrepancia menor; revisar si cumple normas', '2026-02-05', 'Descartado',  'lucia.martin'),
    (8, 20, 15, 'Calificación falsa', 'Cuenta reciente con patrón de votos inusual', '2026-10-08', 'Pendiente',   NULL);

-- Comprobación rápida de registros insertados
SELECT 'usuario' AS tabla, COUNT(*) AS registros FROM usuario
UNION ALL
SELECT 'calificacion', COUNT(*) FROM calificacion
UNION ALL
SELECT 'reporte', COUNT(*) FROM reporte;
