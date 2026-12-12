
-- =========================================================
-- PRE-ENTREGA MODULO 4: CONSULTAS MULTICAPA
-- =========================================================


-- ---------------------------------------------------------
-- CONSULTA 1: RENTABILIDAD POR CATEGORIA
--
-- Problema de negocio:
-- Identificar las categorias que generan mayores ingresos
-- para conocer que areas del negocio tienen mejor rendimiento
-- y orientar las decisiones comerciales.
--
-- Umbral definido en $50.000 de ingresos porque permite
-- identificar categorias que superan ese nivel de facturacion
-- y concentrar el analisis en las categorias con mayor aporte.
-- ---------------------------------------------------------

SELECT
    c.nombre AS categoria,
    SUM(v.cantidad) AS unidades_vendidas,
    SUM(v.cantidad * p.precio) AS ingreso_total
FROM ventas v
INNER JOIN productos p
    ON v.id_producto = p.id_producto
INNER JOIN categorias c
    ON p.id_categoria = c.id_categoria
GROUP BY
    c.id_categoria,
    c.nombre
HAVING SUM(v.cantidad * p.precio) > 50000
ORDER BY ingreso_total DESC;


-- ---------------------------------------------------------
-- CONSULTA 2: CLIENTES SIN COMPRAS
--
-- Problema de negocio:
-- Detectar clientes registrados que todavia no realizaron
-- compras, para planificar acciones comerciales y desarrollar
-- estrategias que permitan recuperar posibles ventas.
--
-- COALESCE permite mostrar cero en lugar de NULL.
-- ---------------------------------------------------------

SELECT
    c.id_cliente,
    c.nombre AS cliente,
    COALESCE(COUNT(v.id_venta), 0) AS total_compras
FROM clientes c
LEFT JOIN ventas v
    ON c.id_cliente = v.id_cliente
GROUP BY
    c.id_cliente,
    c.nombre
HAVING COUNT(v.id_venta) = 0
ORDER BY c.nombre;


-- ---------------------------------------------------------
-- CONSULTA 3: TOP DE COMPRAS POR CLIENTE
--
-- Problema de negocio:
-- Identificar el producto que mas veces compro cada cliente
-- y la fecha de su ultima transaccion para personalizar
-- ofertas y desarrollar estrategias de fidelizacion.
--
-- La subconsulta correlacionada identifica el producto mas
-- comprado por cada cliente mediante COUNT(*) y LIMIT 1.
-- MAX(fecha) permite obtener su ultima transaccion.
-- ---------------------------------------------------------

SELECT
    c.nombre AS cliente,

    COALESCE(
        (
            SELECT p.nombre
            FROM ventas v
            INNER JOIN productos p
                ON v.id_producto = p.id_producto
            WHERE v.id_cliente = c.id_cliente
            GROUP BY p.id_producto, p.nombre
            ORDER BY COUNT(*) DESC, p.nombre ASC
            LIMIT 1
        ),
        'Sin compras'
    ) AS producto_mas_comprado,

    COALESCE(
        (
            SELECT SUM(v.cantidad)
            FROM ventas v
            INNER JOIN productos p
                ON v.id_producto = p.id_producto
            WHERE v.id_cliente = c.id_cliente
            GROUP BY p.id_producto, p.nombre
            ORDER BY COUNT(*) DESC, p.nombre ASC
            LIMIT 1
        ),
        0
    ) AS unidades_compradas,

    (
        SELECT MAX(v.fecha)
        FROM ventas v
        WHERE v.id_cliente = c.id_cliente
    ) AS fecha_ultima_transaccion

FROM clientes c
ORDER BY c.nombre;


-- =========================================================
-- FIN DE LA PRE-ENTREGA MODULO 4
-- =========================================================
