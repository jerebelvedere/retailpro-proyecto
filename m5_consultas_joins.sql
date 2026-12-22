-- M5 - Consultas con JOIN y UNION sobre Ventas_Tech_DB
USE Ventas_Tech_DB;
GO

-- Datos extra para tener casos sin ventas (los usan las consultas 2 y 3)
IF NOT EXISTS (SELECT 1 FROM clientes WHERE id_cliente IN (6, 7))
    INSERT INTO clientes (id_cliente, nombre, email, ciudad, fecha_registro) VALUES
      (6, 'Julián Ortiz', 'julian@mail.com', 'Salta',   '2024-03-20'),
      (7, 'Sofía Paz',    'sofia@mail.com',  'Neuquén', '2024-03-22');

IF NOT EXISTS (SELECT 1 FROM productos WHERE id_producto = 7)
    INSERT INTO productos (id_producto, nombre_producto, id_categoria, precio, stock, activo) VALUES
      (7, 'Webcam HD', 2, 65.00, 25, 1);
GO
-- Consulta 1: Vista base del proyecto (INNER JOIN)
-- Propósito: una fila por venta con cliente, producto, categoría y ciudad.
-- Será la fuente de datos principal de Power BI.
SELECT
    v.id_venta,
    v.fecha_venta,
    c.id_cliente,
    c.nombre                         AS cliente,
    c.ciudad,
    p.nombre_producto                AS producto,
    cat.nombre_categoria             AS categoria,
    v.cantidad,
    v.precio_unitario,
    v.cantidad * v.precio_unitario   AS total_venta
FROM ventas v
INNER JOIN clientes   c   ON v.id_cliente  = c.id_cliente
INNER JOIN productos  p   ON v.id_producto = p.id_producto
INNER JOIN categorias cat ON p.id_categoria = cat.id_categoria
ORDER BY v.fecha_venta, v.id_venta;
-- Consulta 2: Clientes sin ventas (LEFT JOIN)
-- Propósito: detectar clientes registrados que nunca compraron, para que CRM los contacte.
SELECT
    c.nombre,
    c.email,
    c.fecha_registro
FROM clientes c
LEFT JOIN ventas v ON c.id_cliente = v.id_cliente
WHERE v.id_venta IS NULL;
-- Propósito: identificar artículos del catálogo sin movimiento, para el área de producto.
SELECT
    p.nombre_producto,
    cat.nombre_categoria AS categoria,
    p.precio
FROM productos p
INNER JOIN categorias cat ON p.id_categoria = cat.id_categoria
LEFT JOIN  ventas v       ON p.id_producto  = v.id_producto
WHERE v.id_venta IS NULL;
-- Propósito: comparar la facturación de dos tramos del mes.
-- Nota: la base no tiene columna de canal, por eso el origen se define por período.
SELECT origen, SUM(total) AS total_origen
FROM (
    SELECT fecha_venta, cantidad * precio_unitario AS total, 'Del 5 al 10 de marzo' AS origen
    FROM ventas
    WHERE fecha_venta <= '2024-03-10'
    UNION ALL
    SELECT fecha_venta, cantidad * precio_unitario AS total, 'Del 11 al 15 de marzo' AS origen
    FROM ventas
    WHERE fecha_venta >= '2024-03-11'
) AS consolidado
GROUP BY origen;
