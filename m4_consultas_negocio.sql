-- === SECCIÓN 4: VALIDACIÓN ===
SELECT * FROM categorias;   -- esperado: 4 filas
SELECT * FROM clientes;     -- esperado: 5 filas
SELECT * FROM productos;    -- esperado: 6 filas
SELECT * FROM ventas;       -- esperado: 10 filas
GO

-- Consulta 1: Resumen ejecutivo mensual
SELECT
    MONTH(fecha_venta) AS mes,
    SUM(cantidad * precio_unitario) AS total_facturado,
    COUNT(*) AS cantidad_pedidos,
    CAST(AVG(cantidad * precio_unitario) AS DECIMAL(10,2)) AS ticket_promedio
FROM ventas
GROUP BY MONTH(fecha_venta);

-- Consulta 2: Ranking de productos (Top 5 por facturación)
SELECT TOP 5
    id_producto,
    SUM(cantidad)                   AS unidades_vendidas,
    SUM(cantidad * precio_unitario) AS total_generado
FROM ventas
GROUP BY id_producto
ORDER BY total_generado DESC;

-- Consulta 3: Clientes recurrentes (más de un pedido)
SELECT
    id_cliente,
    COUNT(*)                        AS cantidad_pedidos,
    SUM(cantidad * precio_unitario) AS total_gastado
FROM ventas
GROUP BY id_cliente
HAVING COUNT(*) > 1
ORDER BY total_gastado DESC;

-- Consulta 4: Productos por encima / por debajo del promedio de facturación
WITH facturacion_por_producto AS (
    SELECT
        id_producto,
        SUM(cantidad * precio_unitario) AS total_facturado
    FROM ventas
    GROUP BY id_producto
)
SELECT
    id_producto,
    total_facturado,
    CASE
        WHEN total_facturado > (SELECT AVG(total_facturado) FROM facturacion_por_producto)
            THEN 'Por encima'
        ELSE 'Por debajo'
    END AS clasificacion
FROM facturacion_por_producto
ORDER BY total_facturado DESC;
/* HALLAZGOS
   1. El producto 1 (Laptop Pro 15) concentra el 55,9% de la facturación
      (3.600 de 6.444). Dependemos mucho de un solo producto.
   2. El producto 2 (Mouse) es el que más unidades vende (13), pero solo
      aporta el 5,6% de la facturación porque su precio es bajo. Vender
      más unidades no significa facturar más.
   3. El cliente 1 es el que más gasta (2.640, un 41% del total). Conviene
      cuidarlo con una atención especial o un beneficio de fidelidad.
*/
