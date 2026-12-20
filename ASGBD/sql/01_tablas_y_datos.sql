-- ============================================================
-- ASGBD · Tarea 1: estructura e inserción de datos
-- Base de datos: Ryenyt, S.L. (empresa ficticia de calificación de música)
-- Script completo y reejecutable desde cero para MySQL 8 (AWS RDS).
-- Todos los datos personales y bancarios son inventados.
-- Contenido: 5 departamentos, 12 empleados, 15 clientes y 20 proyectos.
-- OJO: al reejecutarlo se borra y se recrea la base de datos «ryenyt».
-- ============================================================

DROP DATABASE IF EXISTS ryenyt;
CREATE DATABASE ryenyt
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;
USE ryenyt;

-- ------------------------------------------------------------
-- Tabla: departamento
-- ------------------------------------------------------------
CREATE TABLE departamento (
    id_departamento INT UNSIGNED AUTO_INCREMENT,
    nombre          VARCHAR(80)  NOT NULL,
    descripcion     VARCHAR(255) NULL,
    CONSTRAINT pk_departamento PRIMARY KEY (id_departamento),
    CONSTRAINT uq_departamento_nombre UNIQUE (nombre)
) ENGINE = InnoDB
  DEFAULT CHARACTER SET = utf8mb4
  COLLATE = utf8mb4_unicode_ci;

-- ------------------------------------------------------------
-- Tabla: empleado
-- ------------------------------------------------------------
CREATE TABLE empleado (
    id_empleado       INT UNSIGNED AUTO_INCREMENT,
    nombre            VARCHAR(60)   NOT NULL,
    apellidos         VARCHAR(100)  NOT NULL,
    dni_nie           VARCHAR(9)    NOT NULL,
    email_corporativo VARCHAR(120)  NOT NULL,
    telefono          VARCHAR(15)   NOT NULL,
    puesto            VARCHAR(80)   NOT NULL,
    fecha_alta        DATE          NOT NULL,
    salario_mensual   DECIMAL(10,2) NOT NULL COMMENT 'Salario mensual bruto en euros',
    iban_nomina       CHAR(24)      NOT NULL,
    id_departamento   INT UNSIGNED  NOT NULL,
    CONSTRAINT pk_empleado PRIMARY KEY (id_empleado),
    CONSTRAINT uq_empleado_dni_nie UNIQUE (dni_nie),
    CONSTRAINT uq_empleado_email UNIQUE (email_corporativo),
    CONSTRAINT uq_empleado_iban UNIQUE (iban_nomina),
    CONSTRAINT chk_empleado_salario CHECK (salario_mensual > 0),
    CONSTRAINT fk_empleado_departamento
        FOREIGN KEY (id_departamento)
        REFERENCES departamento (id_departamento)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
) ENGINE = InnoDB
  DEFAULT CHARACTER SET = utf8mb4
  COLLATE = utf8mb4_unicode_ci;

-- ------------------------------------------------------------
-- Tabla: cliente
-- ------------------------------------------------------------
CREATE TABLE cliente (
    id_cliente            INT UNSIGNED AUTO_INCREMENT,
    nombre_razon_social   VARCHAR(120) NOT NULL,
    nif_cif               VARCHAR(9)   NOT NULL,
    email                 VARCHAR(120) NOT NULL,
    telefono              VARCHAR(15)  NOT NULL,
    direccion             VARCHAR(200) NOT NULL,
    iban                  CHAR(24)     NOT NULL,
    forma_pago            ENUM('Transferencia', 'Domiciliación', 'Tarjeta')
                                       NOT NULL DEFAULT 'Transferencia',
    fecha_alta            DATE         NOT NULL,
    id_empleado_atencion  INT UNSIGNED NOT NULL,
    CONSTRAINT pk_cliente PRIMARY KEY (id_cliente),
    CONSTRAINT uq_cliente_nif_cif UNIQUE (nif_cif),
    CONSTRAINT uq_cliente_email UNIQUE (email),
    CONSTRAINT uq_cliente_iban UNIQUE (iban),
    CONSTRAINT fk_cliente_empleado
        FOREIGN KEY (id_empleado_atencion)
        REFERENCES empleado (id_empleado)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
) ENGINE = InnoDB
  DEFAULT CHARACTER SET = utf8mb4
  COLLATE = utf8mb4_unicode_ci;

-- ------------------------------------------------------------
-- Tabla de negocio: proyecto
-- ------------------------------------------------------------
CREATE TABLE proyecto (
    id_proyecto             INT UNSIGNED AUTO_INCREMENT,
    nombre                  VARCHAR(120)  NOT NULL,
    id_cliente              INT UNSIGNED  NOT NULL,
    id_empleado_responsable INT UNSIGNED  NOT NULL,
    fecha_inicio            DATE          NOT NULL,
    fecha_fin_prevista      DATE          NULL,
    importe                 DECIMAL(12,2) NOT NULL,
    estado                  ENUM('Pendiente', 'En curso', 'Completado', 'Cancelado')
                                          NOT NULL DEFAULT 'Pendiente',
    descripcion             VARCHAR(255)  NULL,
    CONSTRAINT pk_proyecto PRIMARY KEY (id_proyecto),
    CONSTRAINT chk_proyecto_importe CHECK (importe >= 0),
    CONSTRAINT chk_proyecto_fechas
        CHECK (fecha_fin_prevista IS NULL OR fecha_fin_prevista >= fecha_inicio),
    CONSTRAINT fk_proyecto_cliente
        FOREIGN KEY (id_cliente)
        REFERENCES cliente (id_cliente)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,
    CONSTRAINT fk_proyecto_empleado
        FOREIGN KEY (id_empleado_responsable)
        REFERENCES empleado (id_empleado)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
) ENGINE = InnoDB
  DEFAULT CHARACTER SET = utf8mb4
  COLLATE = utf8mb4_unicode_ci;

-- Departamentos (5 registros)
INSERT INTO departamento (id_departamento, nombre, descripcion) VALUES
    (1, 'Plataforma y Datos', 'Infraestructura, datos de calificaciones y soporte a usuarios'),
    (2, 'Desarrollo', 'Aplicación web y móvil de calificación de música'),
    (3, 'Comercial y Alianzas', 'Sellos, artistas, festivales, medios y gestión de ventas'),
    (4, 'Administración', 'Contabilidad, nóminas y gestión administrativa'),
    (5, 'Dirección', 'Dirección y supervisión general de la empresa');

-- Empleados (12 registros)
INSERT INTO empleado
    (id_empleado, nombre, apellidos, dni_nie, email_corporativo, telefono,
     puesto, fecha_alta, salario_mensual, iban_nomina, id_departamento)
VALUES
    (1, 'Lucía', 'Martín Vega', '10111111N', 'lucia.martin@ryenyt-ejemplo.es', '600100001', 'Responsable de plataforma', '2021-03-15', 2850.00, 'ES3099990001990000000001', 1),
    (2, 'Marcos', 'Ruiz Delgado', '10222222X', 'marcos.ruiz@ryenyt-ejemplo.es', '600100002', 'Técnico de datos', '2022-06-01', 2350.00, 'ES1199990002990000000002', 1),
    (3, 'Sara', 'López Herrero', '10333333P', 'sara.lopez@ryenyt-ejemplo.es', '600100003', 'Técnica de soporte a usuarios', '2023-01-16', 1950.00, 'ES8999990003990000000003', 1),
    (4, 'Diego', 'Fernández Soto', '10444444Y', 'diego.fernandez@ryenyt-ejemplo.es', '600100004', 'Desarrollador web', '2020-09-07', 2700.00, 'ES7099990004990000000004', 2),
    (5, 'Nora', 'García Prieto', '10555555G', 'nora.garcia@ryenyt-ejemplo.es', '600100005', 'Desarrolladora de la aplicación', '2022-02-14', 2650.00, 'ES5199990005990000000005', 2),
    (6, 'Hugo', 'Moreno Cano', '10666666W', 'hugo.moreno@ryenyt-ejemplo.es', '600100006', 'Diseñador UX/UI', '2023-05-08', 2200.00, 'ES3299990006990000000006', 2),
    (7, 'Elena', 'Torres Gil', '10777777T', 'elena.torres@ryenyt-ejemplo.es', '600100007', 'Comercial', '2021-11-22', 2100.00, 'ES1399990007990000000007', 3),
    (8, 'Pablo', 'Navarro León', '10888888K', 'pablo.navarro@ryenyt-ejemplo.es', '600100008', 'Comercial', '2022-02-07', 2050.00, 'ES9199990008990000000008', 3),
    (9, 'Carmen', 'Ortega Ruiz', '10999999L', 'carmen.ortega@ryenyt-ejemplo.es', '600100009', 'Responsable comercial', '2019-04-01', 3100.00, 'ES7299990009990000000009', 3),
    (10, 'Iván', 'Serrano Paz', '11111110V', 'ivan.serrano@ryenyt-ejemplo.es', '600100010', 'Administrativo', '2022-10-03', 1850.00, 'ES5399990010990000000010', 4),
    (11, 'Marta', 'Vidal Roca', '11222221S', 'marta.vidal@ryenyt-ejemplo.es', '600100011', 'Contable', '2020-01-20', 2400.00, 'ES3499990011990000000011', 4),
    (12, 'Álvaro', 'Campos Nieto', '11333332J', 'alvaro.campos@ryenyt-ejemplo.es', '600100012', 'Director general', '2018-07-09', 3600.00, 'ES1599990012990000000012', 5);

-- Clientes (15 registros)
INSERT INTO cliente
    (id_cliente, nombre_razon_social, nif_cif, email, telefono, direccion,
     iban, forma_pago, fecha_alta, id_empleado_atencion)
VALUES
    (1, 'Discográfica Horizonte S.L.', 'B10123453', 'contacto01@cliente-ejemplo.es', '947100001', 'Calle Industria 12, 09007 Burgos', 'ES7099990101990000000101', 'Transferencia', '2022-01-18', 7),
    (2, 'Sello Sonríe Records S.L.', 'B10246908', 'contacto02@cliente-ejemplo.es', '947100002', 'Avenida de la Paz 45, 09004 Burgos', 'ES5199990102990000000102', 'Domiciliación', '2022-03-02', 7),
    (3, 'Promotora Mirador del Río S.A.', 'A10370351', 'contacto03@cliente-ejemplo.es', '947100003', 'Paseo del Espolón 8, 09003 Burgos', 'ES3299990103990000000103', 'Transferencia', '2021-06-14', 9),
    (4, 'Academia de Música Aprende Más S.L.', 'B10493807', 'contacto04@cliente-ejemplo.es', '947100004', 'Calle San Pablo 21, 09002 Burgos', 'ES1399990104990000000104', 'Domiciliación', '2023-09-05', 8),
    (5, 'Festival Vega Norte S.L.', 'B10617256', 'contacto05@cliente-ejemplo.es', '947100005', 'Polígono Villalonquéjar, nave 14, 09001 Burgos', 'ES9199990105990000000105', 'Transferencia', '2020-11-30', 9),
    (6, 'Sala de Conciertos La Brasa S.L.', 'B10740702', 'contacto06@cliente-ejemplo.es', '947100006', 'Calle Sombrerería 3, 09003 Burgos', 'ES7299990106990000000106', 'Tarjeta', '2024-01-22', 8),
    (7, 'Editorial Musical Llave Maestra S.L.', 'B10864155', 'contacto07@cliente-ejemplo.es', '947100007', 'Calle Vitoria 56, 09004 Burgos', 'ES5399990107990000000107', 'Transferencia', '2022-08-19', 7),
    (8, 'Estudio de Grabación Forma Total S.L.', 'B10987600', 'contacto08@cliente-ejemplo.es', '947100008', 'Avenida Cantabria 33, 09006 Burgos', 'ES3499990108990000000108', 'Domiciliación', '2023-02-27', 8),
    (9, 'Instrumentos El Tintero S.L.', 'B11111051', 'contacto09@cliente-ejemplo.es', '947100009', 'Calle Almirante Bonifaz 10, 09003 Burgos', 'ES1599990109990000000109', 'Tarjeta', '2024-05-13', 7),
    (10, 'Productora Piedra Viva S.A.', 'A11234507', 'contacto10@cliente-ejemplo.es', '947100010', 'Calle Madrid 70, 09001 Burgos', 'ES9399990110990000000110', 'Transferencia', '2019-10-07', 9),
    (11, 'Radio Onda Natural S.L.', 'B11357951', 'contacto11@cliente-ejemplo.es', '947100011', 'Calle Francisco Grandmontagne 5, 09007 Burgos', 'ES7499990111990000000111', 'Domiciliación', '2022-12-01', 8),
    (12, 'Luthería Rueda Libre S.L.', 'B11481405', 'contacto12@cliente-ejemplo.es', '947100012', 'Calle Alcalde Martín Cobos 18, 09007 Burgos', 'ES5599990112990000000112', 'Transferencia', '2023-06-20', 7),
    (13, 'Escuela de Música Arcoíris S.L.', 'B11604857', 'contacto13@cliente-ejemplo.es', '947100013', 'Calle Rosa Chacel 2, 09007 Burgos', 'ES3699990113990000000113', 'Domiciliación', '2024-03-11', 8),
    (14, 'Revista Ritmo Total S.A.', 'A11728300', 'contacto14@cliente-ejemplo.es', '947100014', 'Avenida del Cid Campeador 90, 09005 Burgos', 'ES1799990114990000000114', 'Transferencia', '2021-04-26', 9),
    (15, 'Promotora Pétalos S.L.', 'B11851755', 'contacto15@cliente-ejemplo.es', '947100015', 'Calle Santander 6, 09004 Burgos', 'ES9599990115990000000115', 'Tarjeta', '2024-09-16', 7);

-- Proyectos (20 registros)
INSERT INTO proyecto
    (id_proyecto, nombre, id_cliente, id_empleado_responsable, fecha_inicio,
     fecha_fin_prevista, importe, estado, descripcion)
VALUES
    (1, 'Informe de calificaciones del catálogo', 1, 1, '2026-01-12', '2026-03-27', 12500.00, 'Completado', 'Análisis de notas y reseñas de los lanzamientos del sello'),
    (2, 'Ficha verificada de artista', 2, 4, '2026-02-02', '2026-04-10', 4800.00, 'Completado', 'Página verificada con discografía y calificaciones'),
    (3, 'Ranking de directos del festival', 3, 2, '2026-02-16', '2026-05-29', 18900.00, 'Completado', 'Calificación de actuaciones y lista de mejor valorados'),
    (4, 'Listas de escucha valoradas del curso', 4, 5, '2026-03-02', '2026-07-17', 15200.00, 'Completado', 'Listas por nivel con notas del alumnado'),
    (5, 'Panel de audiencia del festival', 5, 1, '2026-03-23', '2026-08-28', 21400.00, 'Completado', 'Datos agregados de gustos y calificaciones del público'),
    (6, 'Calificación de conciertos con códigos QR', 6, 6, '2026-04-06', '2026-05-15', 1900.00, 'Completado', 'QR en sala para puntuar la actuación al salir'),
    (7, 'Buscador de lanzamientos valorados', 7, 4, '2026-04-20', '2026-09-11', 9800.00, 'Completado', 'Catálogo editorial ordenado por nota de la comunidad'),
    (8, 'Reserva de sesiones de grabación', 8, 5, '2026-05-04', '2026-08-21', 7600.00, 'Completado', 'Reservas del estudio con reseñas de artistas'),
    (9, 'Valoraciones de instrumentos en tienda', 9, 6, '2026-08-31', '2027-01-15', 6400.00, 'En curso', 'Fichas de instrumentos con notas de compradores'),
    (10, 'Gestión documental de derechos musicales', 10, 1, '2026-09-14', '2027-02-26', 17300.00, 'En curso', 'Archivo de contratos, licencias y facturas'),
    (11, 'Boletín de novedades mejor valoradas', 11, 3, '2026-09-28', '2026-12-11', 3200.00, 'Completado', 'Envío semanal con los lanzamientos mejor puntuados'),
    (12, 'Agenda de reparación de instrumentos', 12, 5, '2026-10-05', '2027-02-12', 8900.00, 'En curso', 'Citas de luthería y avisos al cliente'),
    (13, 'Listas de clase y comunicación con familias', 13, 4, '2026-10-19', '2027-01-29', 5400.00, 'En curso', 'Escuchas valoradas y circulares para familias'),
    (14, 'Auditoría de calificaciones falsas', 14, 1, '2026-11-02', '2027-01-22', 11800.00, 'En curso', 'Detección de cuentas y notas fraudulentas'),
    (15, 'Campaña de descubrimiento de artistas', 15, 6, '2026-11-16', '2026-12-23', 4100.00, 'En curso', 'Promoción de artistas emergentes mejor valorados'),
    (16, 'Mantenimiento anual de la ficha del sello', 1, 3, '2026-11-30', '2027-11-29', 7200.00, 'En curso', 'Actualización de catálogo y soporte durante un año'),
    (17, 'Integración del catálogo editorial', 10, 2, '2027-01-11', '2027-03-26', 13600.00, 'Pendiente', 'Carga automática de lanzamientos y metadatos'),
    (18, 'Programa de fidelización del estudio', 8, 5, '2027-01-25', '2027-05-14', 6900.00, 'Pendiente', 'Puntos y recompensas para artistas habituales'),
    (19, 'Intranet para el equipo del festival', 3, 4, '2027-02-08', '2027-06-18', 10400.00, 'Pendiente', 'Turnos, acreditaciones y avisos internos del personal'),
    (20, 'Copias de seguridad del catálogo', 14, 2, '2027-02-22', '2027-03-26', 5600.00, 'Pendiente', 'Respaldo diario cifrado de calificaciones y reseñas');

-- Comprobación rápida de registros insertados
SELECT 'departamento' AS tabla, COUNT(*) AS registros FROM departamento
UNION ALL
SELECT 'empleado', COUNT(*) FROM empleado
UNION ALL
SELECT 'cliente', COUNT(*) FROM cliente
UNION ALL
SELECT 'proyecto', COUNT(*) FROM proyecto;
