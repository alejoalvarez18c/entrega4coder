-- Base de datos: Ventas_Tech_DB
-- Motor: Microsoft SQL Server
-- Consultas de negocio sobre la tabla dbo.ventas.

USE [Ventas_Tech_DB];
GO

-- ============================================================
-- CONSULTA 1: Resumen ejecutivo mensual
-- Total facturado, cantidad de pedidos y ticket promedio por mes.
-- ============================================================
SELECT
    MONTH(fecha_venta) AS mes,
    SUM(cantidad * precio_unitario) AS total_facturado,
    COUNT(*) AS cantidad_pedidos,
    AVG(cantidad * precio_unitario) AS ticket_promedio
FROM dbo.ventas
GROUP BY MONTH(fecha_venta)
ORDER BY mes;
GO

-- ============================================================
-- CONSULTA 2: Ranking de los 5 productos con mayor facturación
-- Muestra unidades vendidas y total facturado por producto.
-- ============================================================
SELECT TOP (5)
    id_producto,
    SUM(cantidad) AS unidades_vendidas,
    SUM(cantidad * precio_unitario) AS total_facturado
FROM dbo.ventas
GROUP BY id_producto
ORDER BY total_facturado DESC;
GO

-- ============================================================
-- CONSULTA 3: Clientes recurrentes
-- Clientes con más de un pedido, cantidad de pedidos y gasto total.
-- ============================================================
SELECT
    id_cliente,
    COUNT(*) AS cantidad_pedidos,
    SUM(cantidad * precio_unitario) AS total_gastado
FROM dbo.ventas
GROUP BY id_cliente
HAVING COUNT(*) > 1
ORDER BY cantidad_pedidos DESC, total_gastado DESC;
GO

-- ============================================================
-- CONSULTA 4: Facturación por producto frente al promedio
-- El promedio se calcula sobre los totales facturados por producto,
-- no sobre las filas individuales de ventas.
-- ============================================================
;WITH FacturacionPorProducto AS (
    SELECT
        id_producto,
        SUM(cantidad * precio_unitario) AS total_facturado
    FROM dbo.ventas
    GROUP BY id_producto
),
PromedioPorProducto AS (
    SELECT AVG(total_facturado) AS promedio_facturado
    FROM FacturacionPorProducto
)
SELECT
    f.id_producto,
    f.total_facturado,
    p.promedio_facturado,
    CASE
        WHEN f.total_facturado > p.promedio_facturado THEN 'Por encima'
        WHEN f.total_facturado < p.promedio_facturado THEN 'Por debajo'
        ELSE 'Igual al promedio'
    END AS comparacion_con_promedio
FROM FacturacionPorProducto AS f
CROSS JOIN PromedioPorProducto AS p
ORDER BY f.total_facturado DESC;
GO

-- ============================================================
-- HALLAZGOS
-- 1. En marzo de 2024 se facturaron $6.444 en 10 pedidos; el ticket
--    promedio fue de $644,40.
-- 2. El producto 1 fue el de mayor facturación, con $3.600, cerca del
--    55,9 % del total mensual.
-- 3. Los cinco clientes realizaron 2 pedidos cada uno; el mayor gasto
--    acumulado fue el del cliente 1, con $2.640.
-- ============================================================
