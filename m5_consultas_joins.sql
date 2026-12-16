-- ==========================================================
-- Pre-entrega 5 - Consultas con JOINs
-- Base: Ventas_Tech_DB
-- ==========================================================

-- Primero agregamos los casos sin ventas para que las consultas 2 y 3 devuelvan filas
INSERT INTO clientes (id_cliente, nombre, email, ciudad, fecha_registro) VALUES
  (6, 'Julián Ortiz', 'julian@mail.com', 'Salta', '2024-03-20'),
  (7, 'Sofía Paz', 'sofia@mail.com', 'Neuquén', '2024-03-22');
INSERT INTO productos (id_producto, nombre_producto, id_categoria, precio, stock, activo) VALUES
  (7, 'Webcam HD', 2, 65.00, 25, 1);

-- Consulta 1: Vista base del proyecto (INNER JOIN)
-- Propósito: vista única para Power BI con venta + cliente + producto + categoría.
SELECT
    v.fecha_venta AS fecha,
    c.id_cliente,
    c.nombre AS cliente,
    c.ciudad AS region,
    p.nombre_producto AS producto,
    cat.nombre_categoria AS categoria,
    v.cantidad,
    v.precio_unitario,
    v.cantidad * v.precio_unitario AS total_venta
FROM ventas v
INNER JOIN clientes c ON v.id_cliente = c.id_cliente
INNER JOIN productos p ON v.id_producto = p.id_producto
INNER JOIN categorias cat ON p.id_categoria = cat.id_categoria
ORDER BY v.fecha_venta;
-- Hallazgo: La vista une cada venta con su cliente, producto y categoría, lista para usar como fuente en Power BI.

-- Consulta 2: Clientes sin ventas (LEFT JOIN)
-- Propósito: detectar clientes registrados que nunca compraron, para que CRM los contacte.
SELECT c.nombre, c.email, c.fecha_registro
FROM clientes c
LEFT JOIN ventas v ON c.id_cliente = v.id_cliente
WHERE v.id_venta IS NULL;
-- Hallazgo: 2 de los clientes registrados nunca compraron (Julián Ortiz y Sofía Paz). CRM puede contactarlos con una oferta de bienvenida.

-- Consulta 3: Productos sin ventas (LEFT JOIN)
-- Propósito: identificar artículos del catálogo sin movimiento, para que el área de producto los revise.
SELECT p.nombre_producto, cat.nombre_categoria AS categoria, p.precio
FROM productos p
LEFT JOIN ventas v ON p.id_producto = v.id_producto
LEFT JOIN categorias cat ON p.id_categoria = cat.id_categoria
WHERE v.id_venta IS NULL;
-- Hallazgo: 1 producto del catálogo no tiene ventas (Webcam HD, de Accesorios). El área de producto debería revisar su precio o visibilidad.

-- Consulta 4: Consolidado por canal (UNION ALL)
-- Propósito: comparar el total vendido por canal usando una columna canal creada como texto fijo.
SELECT canal, SUM(total) AS total_canal
FROM (
    SELECT fecha_venta, cantidad * precio_unitario AS total, 'Online' AS canal
    FROM ventas
    WHERE fecha_venta < '2026-04-01'
    UNION ALL
    SELECT fecha_venta, cantidad * precio_unitario AS total, 'Presencial' AS canal
    FROM ventas
    WHERE fecha_venta >= '2026-04-01'
) AS consolidado
GROUP BY canal;
-- Hallazgo: El consolidado muestra cuánto vendió cada canal (Online vs Presencial) sin perder ninguna venta, porque UNION ALL conserva todas las filas.
