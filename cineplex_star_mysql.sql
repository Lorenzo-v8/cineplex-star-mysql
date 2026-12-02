-- =============================================================
-- CINEPLEX STAR - MODELO FISICO 
-- =============================================================

CREATE DATABASE IF NOT EXISTS cineplex_star
    CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE cineplex_star;

-- Estructura

CREATE TABLE genero (
    id_genero INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(50) NOT NULL UNIQUE
) ENGINE = InnoDB;

CREATE TABLE pelicula (
    id_pelicula INT AUTO_INCREMENT PRIMARY KEY,
    titulo VARCHAR(150) NOT NULL,
    anio_estreno SMALLINT NOT NULL,
    duracion SMALLINT NOT NULL,
    CONSTRAINT chk_pelicula_anio CHECK (anio_estreno BETWEEN 1888 AND 2100),
    CONSTRAINT chk_pelicula_duracion CHECK (duracion > 0)
) ENGINE = InnoDB;

CREATE TABLE pelicula_genero (
    id_pelicula INT NOT NULL,
    id_genero INT NOT NULL,
    PRIMARY KEY (id_pelicula, id_genero),
    CONSTRAINT fk_pg_pelicula FOREIGN KEY (id_pelicula)
        REFERENCES pelicula (id_pelicula)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_pg_genero FOREIGN KEY (id_genero)
        REFERENCES genero (id_genero)
        ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE = InnoDB;

CREATE TABLE sala (
    id_sala INT AUTO_INCREMENT PRIMARY KEY,
    num_sala INT NOT NULL UNIQUE,
    capacidad SMALLINT NOT NULL,
    CONSTRAINT chk_sala_numero CHECK (num_sala BETWEEN 1 AND 8),
    CONSTRAINT chk_sala_capacidad CHECK (capacidad BETWEEN 1 AND 260)
) ENGINE = InnoDB;

CREATE TABLE asiento (
    id_asiento INT AUTO_INCREMENT PRIMARY KEY,
    id_sala INT NOT NULL,
    fila CHAR(1) NOT NULL,
    numero SMALLINT NOT NULL,
    CONSTRAINT uq_asiento_fisico UNIQUE (id_sala, fila, numero),
    CONSTRAINT chk_asiento_fila CHECK
        (fila IN ('A','B','C','D','E','F','G','H','I','J','K','L','M')),
    CONSTRAINT chk_asiento_numero CHECK (numero BETWEEN 1 AND 20),
    CONSTRAINT fk_asiento_sala FOREIGN KEY (id_sala)
        REFERENCES sala (id_sala)
        ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE = InnoDB;

CREATE TABLE funcion (
    id_funcion INT AUTO_INCREMENT PRIMARY KEY,
    id_sala INT NOT NULL,
    id_pelicula INT NOT NULL,
    fecha_hora_inicio DATETIME NOT NULL,
    precio_base DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    CONSTRAINT uq_funcion_sala_fecha UNIQUE (id_sala, fecha_hora_inicio),
    CONSTRAINT chk_funcion_precio CHECK (precio_base >= 0),
    CONSTRAINT fk_funcion_sala FOREIGN KEY (id_sala)
        REFERENCES sala (id_sala)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_funcion_pelicula FOREIGN KEY (id_pelicula)
        REFERENCES pelicula (id_pelicula)
        ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE = InnoDB;

CREATE TABLE cliente (
    id_cliente INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(60) NOT NULL,
    apellido VARCHAR(60) NOT NULL,
    dni VARCHAR(15) NOT NULL UNIQUE,
    fecha_nacimiento DATE NULL DEFAULT NULL
) ENGINE = InnoDB;

CREATE TABLE venta (
    id_venta INT AUTO_INCREMENT PRIMARY KEY,
    id_cliente INT NOT NULL,
    fecha_hora DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    canal VARCHAR(15) NOT NULL DEFAULT 'Boleteria',
    precio_total DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    CONSTRAINT chk_venta_canal CHECK (canal IN ('Boleteria', 'Web')),
    CONSTRAINT chk_venta_total CHECK (precio_total >= 0),
    CONSTRAINT fk_venta_cliente FOREIGN KEY (id_cliente)
        REFERENCES cliente (id_cliente)
        ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE = InnoDB;

CREATE TABLE producto (
    id_producto INT AUTO_INCREMENT PRIMARY KEY,
    nom_producto VARCHAR(100) NOT NULL UNIQUE,
    precio_actual DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    descripcion VARCHAR(255) NULL DEFAULT NULL,
    CONSTRAINT chk_producto_precio CHECK (precio_actual >= 0)
) ENGINE = InnoDB;

CREATE TABLE entradas (
    id_entrada INT AUTO_INCREMENT PRIMARY KEY,
    id_funcion INT NOT NULL,
    id_asiento INT NOT NULL,
    id_venta INT NOT NULL,
    precio DECIMAL(10,2) NOT NULL,
    -- Impide vender el mismo asiento dos veces para la misma funcion.
    CONSTRAINT uq_entrada_funcion_asiento UNIQUE (id_funcion, id_asiento),
    CONSTRAINT chk_entrada_precio CHECK (precio >= 0),
    CONSTRAINT fk_entrada_funcion FOREIGN KEY (id_funcion)
        REFERENCES funcion (id_funcion)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_entrada_asiento FOREIGN KEY (id_asiento)
        REFERENCES asiento (id_asiento)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_entrada_venta FOREIGN KEY (id_venta)
        REFERENCES venta (id_venta)
        ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE = InnoDB;

CREATE TABLE detalle_ventas (
    id_producto INT NOT NULL,
    id_venta INT NOT NULL,
    cantidad INT NOT NULL DEFAULT 1,
    precio_unitario DECIMAL(10,2) NOT NULL,
    PRIMARY KEY (id_producto, id_venta),
    CONSTRAINT chk_detalle_cantidad CHECK (cantidad > 0),
    CONSTRAINT chk_detalle_precio CHECK (precio_unitario >= 0),
    CONSTRAINT fk_detalle_producto FOREIGN KEY (id_producto)
        REFERENCES producto (id_producto)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_detalle_venta FOREIGN KEY (id_venta)
        REFERENCES venta (id_venta)
        ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE = InnoDB;

-- 2. Triggers

DELIMITER $$
CREATE TRIGGER validar_sala_entrada_insert
BEFORE INSERT ON entradas
FOR EACH ROW
BEGIN
    DECLARE sala_funcion INT;
    DECLARE sala_asiento INT;

    SELECT id_sala INTO sala_funcion
    FROM funcion WHERE id_funcion = NEW.id_funcion;

    SELECT id_sala INTO sala_asiento
    FROM asiento WHERE id_asiento = NEW.id_asiento;

    IF sala_funcion <> sala_asiento THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'El asiento no pertenece a la sala de la funcion';
    END IF;
END$$

CREATE TRIGGER validar_sala_entrada_update
BEFORE UPDATE ON entradas
FOR EACH ROW
BEGIN
    DECLARE sala_funcion INT;
    DECLARE sala_asiento INT;

    SELECT id_sala INTO sala_funcion
    FROM funcion WHERE id_funcion = NEW.id_funcion;

    SELECT id_sala INTO sala_asiento
    FROM asiento WHERE id_asiento = NEW.id_asiento;

    IF sala_funcion <> sala_asiento THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'El asiento no pertenece a la sala de la funcion';
    END IF;
END$$
DELIMITER ;

-- Datos de prueba

INSERT INTO genero (id_genero, nombre) VALUES
(1, 'Accion'), (2, 'Ciencia ficcion'), (3, 'Drama'),
(4, 'Animacion'), (5, 'Comedia');

INSERT INTO pelicula (id_pelicula, titulo, anio_estreno, duracion) VALUES
(1, 'Avatar: El camino del agua', 2022, 192),
(2, 'El origen', 2010, 148),
(3, 'Intensamente 2', 2024, 96),
(4, 'Duna: Parte dos', 2024, 166),
(5, 'Barbie', 2023, 114);

INSERT INTO pelicula_genero (id_pelicula, id_genero) VALUES
(1, 1), (1, 2), (2, 1), (2, 2),
(3, 4), (4, 2), (4, 3), (5, 5);

INSERT INTO sala (id_sala, num_sala, capacidad) VALUES
(1, 1, 200), (2, 2, 160), (3, 3, 180), (4, 4, 150),
(5, 5, 220), (6, 6, 200), (7, 7, 140), (8, 8, 180);

-- Para operar el cine deben cargarse todos los asientos fisicos.
INSERT INTO asiento (id_asiento, id_sala, fila, numero) VALUES
(1,1,'A',1), (2,1,'A',2), (3,1,'A',3), (4,1,'A',4), (5,1,'A',5),
(6,2,'A',1), (7,2,'A',2), (8,2,'A',3), (9,2,'A',4), (10,2,'A',5),
(11,3,'A',1), (12,3,'A',2), (13,3,'A',3), (14,3,'A',4), (15,3,'A',5),
(16,4,'A',1), (17,4,'A',2), (18,4,'A',3), (19,4,'A',4), (20,4,'A',5),
(21,5,'A',1), (22,5,'A',2), (23,5,'A',3), (24,5,'A',4), (25,5,'A',5),
(26,6,'A',1), (27,6,'A',2), (28,6,'A',3), (29,6,'A',4), (30,6,'A',5),
(31,7,'A',1), (32,7,'A',2), (33,7,'A',3), (34,7,'A',4), (35,7,'A',5),
(36,8,'A',1), (37,8,'A',2), (38,8,'A',3), (39,8,'A',4), (40,8,'A',5);

INSERT INTO funcion
(id_funcion, id_sala, id_pelicula, fecha_hora_inicio, precio_base) VALUES
(1, 1, 1, '2026-12-05 20:00:00', 5000.00),
(2, 1, 2, '2026-12-05 23:30:00', 5500.00),
(3, 2, 3, '2026-12-05 20:00:00', 4900.00),
(4, 3, 4, '2026-12-06 19:00:00', 5200.00),
(5, 4, 5, '2026-12-06 18:00:00', 4800.00),
(6, 5, 1, '2026-12-06 21:00:00', 5000.00),
(7, 6, 4, '2026-12-07 20:00:00', 5200.00),
(8, 7, 2, '2026-12-07 22:00:00', 5500.00),
(9, 8, 3, '2026-12-08 17:00:00', 4900.00);

INSERT INTO cliente (id_cliente, nombre, apellido, dni, fecha_nacimiento) VALUES
(1, 'Ana', 'Gomez', '35123456', '1990-04-12'),
(2, 'Luis', 'Perez', '32456789', '1987-08-21'),
(3, 'Maria', 'Lopez', '40876543', '1998-02-05'),
(4, 'Juan', 'Diaz', '38987654', '1994-11-15'),
(5, 'Sofia', 'Torres', '42123456', '2001-06-09');

INSERT INTO producto (id_producto, nom_producto, precio_actual, descripcion) VALUES
(1, 'Pochoclos grandes', 3500.00, 'Balde grande de pochoclos'),
(2, 'Gaseosa', 1600.00, 'Vaso de gaseosa'),
(3, 'Combo pochoclos y gaseosa', 4200.00, 'Combo de dulceria'),
(4, 'Balde de golosinas', 3000.00, 'Golosinas surtidas'),
(5, 'Agua mineral', 900.00, 'Botella de agua');

-- Los totales incluyen tanto entradas como productos de dulceria.
INSERT INTO venta (id_venta, id_cliente, fecha_hora, canal, precio_total) VALUES
(1, 1, '2026-11-28 10:00:00', 'Web', 16700.00),
(2, 2, '2026-11-28 10:20:00', 'Boleteria', 9200.00),
(3, 3, '2026-11-28 11:15:00', 'Web', 14000.00),
(4, 4, '2026-11-29 09:30:00', 'Boleteria', 6700.00),
(5, 5, '2026-11-29 10:45:00', 'Web', 21600.00);

-- El asiento 1 aparece en funciones 1 y 2: esto SI es valido.
INSERT INTO entradas (id_entrada, id_funcion, id_asiento, id_venta, precio) VALUES
(1, 1, 1, 1, 5000.00),
(2, 1, 2, 1, 5000.00),
(3, 1, 3, 2, 5000.00),
(4, 2, 1, 3, 5500.00),
(5, 2, 2, 3, 5500.00),
(6, 3, 6, 4, 4900.00),
(7, 4, 11, 5, 5200.00),
(8, 4, 12, 5, 5200.00);

INSERT INTO detalle_ventas (id_producto, id_venta, cantidad, precio_unitario) VALUES
(1, 1, 1, 3500.00),
(2, 1, 2, 1600.00),
(3, 2, 1, 4200.00),
(4, 3, 1, 3000.00),
(5, 4, 2, 900.00),
(1, 5, 2, 3500.00),
(3, 5, 1, 4200.00);

-- Consultas complejas

-- Consulta 1: entradas vendidas e ingresos por funcion.
SELECT f.id_funcion, p.titulo, s.num_sala, f.fecha_hora_inicio,
       COUNT(e.id_entrada) AS entradas_vendidas,
       COALESCE(SUM(e.precio), 0) AS ingresos_entradas
FROM funcion AS f
INNER JOIN pelicula AS p ON f.id_pelicula = p.id_pelicula
INNER JOIN sala AS s ON f.id_sala = s.id_sala
LEFT JOIN entradas AS e ON f.id_funcion = e.id_funcion
GROUP BY f.id_funcion, p.titulo, s.num_sala, f.fecha_hora_inicio
ORDER BY f.fecha_hora_inicio, s.num_sala;

-- Consulta 2: cantidad de compras y monto gastado por cliente.
SELECT c.id_cliente, c.nombre, c.apellido,
       COUNT(v.id_venta) AS cantidad_compras,
       SUM(v.precio_total) AS total_gastado
FROM cliente AS c
INNER JOIN venta AS v ON c.id_cliente = v.id_cliente
GROUP BY c.id_cliente, c.nombre, c.apellido
ORDER BY total_gastado DESC;

-- Consulta 3: productos mas vendidos e ingresos de dulceria.
SELECT p.id_producto, p.nom_producto,
       SUM(d.cantidad) AS unidades_vendidas,
       SUM(d.cantidad * d.precio_unitario) AS ingresos_dulceria
FROM producto AS p
INNER JOIN detalle_ventas AS d ON p.id_producto = d.id_producto
INNER JOIN venta AS v ON d.id_venta = v.id_venta
GROUP BY p.id_producto, p.nom_producto
HAVING SUM(d.cantidad) >= 2
ORDER BY unidades_vendidas DESC;
