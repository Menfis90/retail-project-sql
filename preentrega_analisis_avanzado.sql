
-- =========================================================
-- PRE-ENTREGA MODULO 5
-- ANALISIS AVANZADO CON WINDOW FUNCTIONS
-- Proyecto: Retail
-- =========================================================


-- =========================================================
-- PARTE 1: CARGA DE DATOS DE PRUEBA
--
-- Problema de negocio:
-- Ampliar el historial de ventas para poder analizar
-- la evolucion mensual de las categorias.
--
-- Se agregan ventas de agosto, septiembre y octubre
-- de 2026 sin modificar las ventas originales.
--
-- Se verifica que cada registro no exista previamente
-- para evitar duplicaciones.
-- =========================================================

INSERT INTO ventas (
    id_cliente,
    id_producto,
    fecha,
    cantidad,
    observacion
)
SELECT
    datos.id_cliente,
    datos.id_producto,
    datos.fecha,
    datos.cantidad,
    datos.observacion
FROM (
    VALUES
    -- AGOSTO 2026
    (1, 1, DATE '2026-08-05', 2, 'Datos de prueba - Modulo 5'),
    (2, 2, DATE '2026-08-12', 1, 'Datos de prueba - Modulo 5'),
    (3, 3, DATE '2026-08-18', 1, 'Datos de prueba - Modulo 5'),
    (4, 5, DATE '2026-08-25', 2, 'Datos de prueba - Modulo 5'),

    -- SEPTIEMBRE 2026
    (1, 2, DATE '2026-09-04', 3, 'Datos de prueba - Modulo 5'),
    (2, 4, DATE '2026-09-10', 1, 'Datos de prueba - Modulo 5'),
    (3, 3, DATE '2026-09-17', 2, 'Datos de prueba - Modulo 5'),
    (4, 5, DATE '2026-09-23', 1, 'Datos de prueba - Modulo 5'),

    -- OCTUBRE 2026
    (1, 4, DATE '2026-10-20', 2, 'Datos de prueba - Modulo 5'),
    (2, 3, DATE '2026-10-22', 1, 'Datos de prueba - Modulo 5')

) AS datos (
    id_cliente,
    id_producto,
    fecha,
    cantidad,
    observacion
)
WHERE NOT EXISTS (
    SELECT 1
    FROM ventas v
    WHERE v.id_cliente = datos.id_cliente
      AND v.id_producto = datos.id_producto
      AND v.fecha = datos.fecha
      AND v.cantidad = datos.cantidad
      AND v.observacion = datos.observacion
);


-- =========================================================
-- PARTE 2: ANALISIS AVANZADO DE VENTAS
-- =========================================================

WITH ventas_mensuales AS (

    -- Agrupar las ventas por mes y categoria.
    -- El monto se calcula multiplicando cantidad por precio.

    SELECT
        DATE_TRUNC('month', v.fecha)::date AS mes,
        c.nombre AS categoria,
        SUM(v.cantidad * p.precio) AS monto

    FROM ventas v

    INNER JOIN productos p
        ON v.id_producto = p.id_producto

    INNER JOIN categorias c
        ON p.id_categoria = c.id_categoria

    GROUP BY
        DATE_TRUNC('month', v.fecha)::date,
        c.nombre
),

metricas_ventana AS (

    -- Calcular el ranking de cada categoria dentro del mes.
    -- Calcular las ventas acumuladas por categoria.
    -- Calcular el promedio historico mensual de cada categoria.

    SELECT
        mes,
        categoria,
        monto,

        RANK() OVER (
            PARTITION BY mes
            ORDER BY monto DESC
        ) AS ranking_mensual,

        SUM(monto) OVER (
            PARTITION BY categoria
            ORDER BY mes
            ROWS BETWEEN UNBOUNDED PRECEDING
            AND CURRENT ROW
        ) AS ventas_acumuladas,

        AVG(monto) OVER (
            PARTITION BY categoria
        ) AS promedio_historico

    FROM ventas_mensuales
)

-- =========================================================
-- PARTE 3: REPORTE FINAL
-- Comparar las ventas mensuales contra el promedio historico.
-- =========================================================

SELECT
    TO_CHAR(mes, 'YYYY-MM') AS mes,
    categoria,
    monto AS venta_mensual,
    ranking_mensual,
    ventas_acumuladas,

    CASE
        WHEN monto >= promedio_historico
            THEN 'Exitoso'
        ELSE 'Bajo el promedio'
    END AS comparativa

FROM metricas_ventana

ORDER BY
    mes,
    ranking_mensual,
    categoria;


-- =========================================================
-- FIN DE LA PRE-ENTREGA MODULO 5
-- =========================================================
