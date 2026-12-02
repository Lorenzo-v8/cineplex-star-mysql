# 🎬 Cineplex Star — Base de datos en MySQL

Modelo físico de una base de datos relacional para la gestión de un complejo de cines: películas, géneros, salas, asientos, funciones, clientes, ventas de entradas y venta de productos de dulcería.

Proyecto realizado para la materia **Gestión de Datos**.

## Qué incluye

El script `cineplex_star_mysql.sql` crea y carga la base completa:

- **Estructura (DDL):** 11 tablas en InnoDB con claves primarias, claves foráneas, restricciones `UNIQUE` y `CHECK`.
- **Triggers:** validan que el asiento de una entrada pertenezca a la sala de la función (en `INSERT` y en `UPDATE`).
- **Datos de prueba:** géneros, películas, salas, asientos, funciones, clientes, productos, ventas, entradas y detalle de ventas.
- **Consultas complejas:** 3 consultas con `JOIN`, `GROUP BY`, `HAVING` y funciones de agregación.

## Modelo de datos

| Tabla | Descripción |
|---|---|
| `genero` | Catálogo de géneros |
| `pelicula` | Películas (título, año de estreno, duración) |
| `pelicula_genero` | Relación N:M entre películas y géneros |
| `sala` | Salas del cine (1 a 8) y su capacidad |
| `asiento` | Asientos físicos de cada sala (fila y número) |
| `funcion` | Proyección de una película en una sala, con fecha, hora y precio base |
| `cliente` | Datos del cliente (DNI único) |
| `venta` | Compra de un cliente, por canal (`Boleteria` o `Web`) |
| `entradas` | Entradas vendidas: asocian función, asiento y venta |
| `producto` | Productos de dulcería |
| `detalle_ventas` | Productos incluidos en cada venta |

### Reglas de integridad destacadas

- Un mismo asiento no puede venderse dos veces para la misma función (`UNIQUE (id_funcion, id_asiento)`).
- No pueden existir dos funciones en la misma sala a la misma hora (`UNIQUE (id_sala, fecha_hora_inicio)`).
- Los precios, cantidades y duraciones deben ser válidos (`CHECK`).
- El canal de venta solo puede ser `Boleteria` o `Web`.
- Un trigger impide registrar una entrada con un asiento que no pertenece a la sala de la función.

## Consultas incluidas

1. **Entradas vendidas e ingresos por función**, incluyendo funciones sin ventas.
2. **Cantidad de compras y monto gastado por cliente.**
3. **Productos más vendidos e ingresos de dulcería** (solo productos con 2 o más unidades vendidas).

## Cómo ejecutarlo

Requisitos: MySQL 8.0.16 o superior (necesario para que se apliquen las restricciones `CHECK`).

Desde la terminal:

```bash
mysql -u root -p < cineplex_star_mysql.sql
```

O desde MySQL Workbench: abrí el archivo y ejecutalo completo (⚡). Se crea la base `cineplex_star` automáticamente.

## Tecnologías

- MySQL 8
- SQL (DDL, DML, triggers y consultas con agregación)

## Autor

**Lorenzo Ciprés** — [GitHub](https://github.com/Lorenzo-v8)
