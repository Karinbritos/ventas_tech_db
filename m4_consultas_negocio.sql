USE Ventas_Tech_DB;
GO

-- Consulta 1 - Resumen ejecutivo mensual
SELECT
    MONTH(fecha_venta) AS mes,
    SUM(cantidad * precio_unitario) AS total_facturado,
    COUNT(*) AS cantidad_pedidos,
    AVG(cantidad * precio_unitario) AS ticket_promedio
FROM ventas
GROUP BY MONTH(fecha_venta)
ORDER BY mes;


-- Consulta 2 - Ranking de productos Top 5
SELECT TOP 5
    id_producto,
    SUM(cantidad) AS unidades_vendidas,
    SUM(cantidad * precio_unitario) AS total_facturado
FROM ventas
GROUP BY id_producto
ORDER BY total_facturado DESC;


-- Consulta 3 - Clientes recurrentes
SELECT
    id_cliente,
    COUNT(*) AS cantidad_pedidos,
    SUM(cantidad * precio_unitario) AS total_gastado
FROM ventas
GROUP BY id_cliente
HAVING COUNT(*) > 1
ORDER BY total_gastado DESC;


-- Consulta 4 - Productos por encima / por debajo del promedio
WITH ventas_por_producto AS (
    SELECT
        id_producto,
        SUM(cantidad * precio_unitario) AS facturacion
    FROM ventas
    GROUP BY id_producto
)
SELECT
    id_producto,
    facturacion,
    CASE WHEN facturacion >= (SELECT AVG(facturacion) FROM ventas_por_producto)
         THEN 'Por encima' ELSE 'Por debajo'
    END AS evaluacion_promedio
FROM ventas_por_producto
ORDER BY id_producto;
