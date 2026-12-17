-- ============================================================================
-- PROYECTO MAQUIRENT GT - FASE 2
-- Script: 03_validacion.sql
-- Descripción: Cinco validaciones de integridad y consistencia (V1 a V5)
-- ============================================================================

-- ============================================================================
-- V1. Concilia conteos por bloque con el origen (archivos CSV)
-- Resultado esperado: diferencia = 0 y estado = 'OK' en las 15 tablas.
-- ============================================================================
SELECT tabla, esperados_csv, cargados_bd, (cargados_bd - esperados_csv) AS diferencia,
       CASE WHEN cargados_bd = esperados_csv THEN 'OK' ELSE 'REVISAR' END AS estado
FROM (
    SELECT '01_DEPARTAMENTO'     AS tabla,   8 AS esperados_csv, COUNT(*) AS cargados_bd FROM DEPARTAMENTO UNION ALL
    SELECT '02_MUNICIPIO',                  13, COUNT(*) FROM MUNICIPIO UNION ALL
    SELECT '03_SUCURSAL',                    8, COUNT(*) FROM SUCURSAL UNION ALL
    SELECT '04_EMPLEADO',                   32, COUNT(*) FROM EMPLEADO UNION ALL
    SELECT '05_CLIENTE',                    60, COUNT(*) FROM CLIENTE UNION ALL
    SELECT '06_CATEGORIA',                   7, COUNT(*) FROM CATEGORIA UNION ALL
    SELECT '07_MARCA',                       8, COUNT(*) FROM MARCA UNION ALL
    SELECT '08_MODELO',                     19, COUNT(*) FROM MODELO UNION ALL
    SELECT '09_UNIDAD',                     84, COUNT(*) FROM UNIDAD UNION ALL
    SELECT '10_CONTRATO',                  213, COUNT(*) FROM CONTRATO UNION ALL
    SELECT '11_PAGO',                      192, COUNT(*) FROM PAGO UNION ALL
    SELECT '12_DEVOLUCION',                180, COUNT(*) FROM DEVOLUCION UNION ALL
    SELECT '13_DETALLE_CONTRATO',          348, COUNT(*) FROM DETALLE_CONTRATO UNION ALL
    SELECT '14_INSPECCION',                314, COUNT(*) FROM INSPECCION UNION ALL
    SELECT '15_MANTENIMIENTO',              59, COUNT(*) FROM MANTENIMIENTO
)
ORDER BY tabla;

-- ============================================================================
-- V2. Verifica ausencia de duplicados en identificadores de negocio
-- Resultado esperado: 0 filas (sin duplicados en claves naturales/alternativas).
-- ============================================================================
SELECT 'MUNICIPIO (depto, nombre)' AS entidad, DEPARTAMENTO_id_departamento || ' - ' || nombre AS valor_duplicado, COUNT(*) AS repeticiones
FROM MUNICIPIO GROUP BY DEPARTAMENTO_id_departamento, nombre HAVING COUNT(*) > 1
UNION ALL
SELECT 'EMPLEADO (correo)', correo, COUNT(*)
FROM EMPLEADO GROUP BY correo HAVING COUNT(*) > 1
UNION ALL
SELECT 'CLIENTE (tipo_doc, num_doc)', tipo_documento || ' - ' || numero_documento, COUNT(*)
FROM CLIENTE GROUP BY tipo_documento, numero_documento HAVING COUNT(*) > 1
UNION ALL
SELECT 'UNIDAD (numero_serie)', numero_serie, COUNT(*)
FROM UNIDAD GROUP BY numero_serie HAVING COUNT(*) > 1
UNION ALL
SELECT 'DEVOLUCION (contrato)', CONTRATO_id_contrato, COUNT(*)
FROM DEVOLUCION GROUP BY CONTRATO_id_contrato HAVING COUNT(*) > 1
UNION ALL
SELECT 'INSPECCION (devolucion, unidad)', DEVOLUCION_id_devolucion || ' - ' || UNIDAD_id_unidad, COUNT(*)
FROM INSPECCION GROUP BY DEVOLUCION_id_devolucion, UNIDAD_id_unidad HAVING COUNT(*) > 1
UNION ALL
SELECT 'MANTENIMIENTO (inspeccion)', INSPECCION_id_inspeccion, COUNT(*)
FROM MANTENIMIENTO WHERE INSPECCION_id_inspeccion IS NOT NULL GROUP BY INSPECCION_id_inspeccion HAVING COUNT(*) > 1;

-- ============================================================================
-- V3. Verifica ausencia de referencias huérfanas (integridad referencial)
-- Resultado esperado: huerfanos = 0 en todas las relaciones.
-- ============================================================================
SELECT 'MUNICIPIO -> DEPARTAMENTO' AS relacion, COUNT(*) AS huerfanos
FROM MUNICIPIO m LEFT JOIN DEPARTAMENTO d ON m.DEPARTAMENTO_id_departamento = d.id_departamento WHERE d.id_departamento IS NULL
UNION ALL
SELECT 'SUCURSAL -> MUNICIPIO', COUNT(*)
FROM SUCURSAL s LEFT JOIN MUNICIPIO m ON s.MUNICIPIO_id_municipio = m.id_municipio WHERE m.id_municipio IS NULL
UNION ALL
SELECT 'EMPLEADO -> SUCURSAL', COUNT(*)
FROM EMPLEADO e LEFT JOIN SUCURSAL s ON e.SUCURSAL_id_sucursal = s.id_sucursal WHERE s.id_sucursal IS NULL
UNION ALL
SELECT 'MODELO -> CATEGORIA/MARCA', COUNT(*)
FROM MODELO mo LEFT JOIN CATEGORIA c ON mo.CATEGORIA_id_categoria = c.id_categoria
LEFT JOIN MARCA ma ON mo.MARCA_id_marca = ma.id_marca WHERE c.id_categoria IS NULL OR ma.id_marca IS NULL
UNION ALL
SELECT 'UNIDAD -> MODELO/SUCURSAL', COUNT(*)
FROM UNIDAD u LEFT JOIN MODELO mo ON u.MODELO_id_modelo = mo.id_modelo
LEFT JOIN SUCURSAL s ON u.SUCURSAL_id_sucursal = s.id_sucursal WHERE mo.id_modelo IS NULL OR s.id_sucursal IS NULL
UNION ALL
SELECT 'CONTRATO -> CLIENTE/SUCURSAL/EMPLEADO', COUNT(*)
FROM CONTRATO c LEFT JOIN CLIENTE cl ON c.CLIENTE_id_cliente = cl.id_cliente
LEFT JOIN SUCURSAL s ON c.SUCURSAL_id_sucursal = s.id_sucursal
LEFT JOIN EMPLEADO e ON c.EMPLEADO_id_empleado = e.id_empleado
WHERE cl.id_cliente IS NULL OR s.id_sucursal IS NULL OR e.id_empleado IS NULL
UNION ALL
SELECT 'DETALLE_CONTRATO -> CONTRATO/UNIDAD', COUNT(*)
FROM DETALLE_CONTRATO dc LEFT JOIN CONTRATO c ON dc.CONTRATO_id_contrato = c.id_contrato
LEFT JOIN UNIDAD u ON dc.UNIDAD_id_unidad = u.id_unidad WHERE c.id_contrato IS NULL OR u.id_unidad IS NULL
UNION ALL
SELECT 'PAGO -> CONTRATO', COUNT(*)
FROM PAGO p LEFT JOIN CONTRATO c ON p.CONTRATO_id_contrato = c.id_contrato WHERE c.id_contrato IS NULL
UNION ALL
SELECT 'DEVOLUCION -> CONTRATO/EMPLEADO', COUNT(*)
FROM DEVOLUCION dv LEFT JOIN CONTRATO c ON dv.CONTRATO_id_contrato = c.id_contrato
LEFT JOIN EMPLEADO e ON dv.EMPLEADO_id_empleado = e.id_empleado WHERE c.id_contrato IS NULL OR e.id_empleado IS NULL
UNION ALL
SELECT 'INSPECCION -> DEVOLUCION/UNIDAD', COUNT(*)
FROM INSPECCION i LEFT JOIN DEVOLUCION dv ON i.DEVOLUCION_id_devolucion = dv.id_devolucion
LEFT JOIN UNIDAD u ON i.UNIDAD_id_unidad = u.id_unidad WHERE dv.id_devolucion IS NULL OR u.id_unidad IS NULL
UNION ALL
SELECT 'MANTENIMIENTO -> UNIDAD/EMPLEADO/INSPECCION', COUNT(*)
FROM MANTENIMIENTO mn LEFT JOIN UNIDAD u ON mn.UNIDAD_id_unidad = u.id_unidad
LEFT JOIN EMPLEADO e ON mn.EMPLEADO_id_empleado = e.id_empleado
LEFT JOIN INSPECCION i ON mn.INSPECCION_id_inspeccion = i.id_inspeccion
WHERE u.id_unidad IS NULL OR e.id_empleado IS NULL OR (mn.INSPECCION_id_inspeccion IS NOT NULL AND i.id_inspeccion IS NULL);

-- ============================================================================
-- V4. Verifica coherencia de estados, alquileres activos y mantenimientos en proceso
-- Resultado esperado: inconsistencias = 0 en todas las reglas.
-- ============================================================================
SELECT 'Unidades en contrato activo que NO están en estado alquilada' AS validacion, COUNT(*) AS inconsistencias
FROM DETALLE_CONTRATO dc
JOIN CONTRATO c ON dc.CONTRATO_id_contrato = c.id_contrato
JOIN UNIDAD u ON dc.UNIDAD_id_unidad = u.id_unidad
WHERE c.estado = 'activo' AND u.estado_operativo <> 'alquilada'
UNION ALL
SELECT 'Unidades en estado alquilada sin contrato activo', COUNT(*)
FROM UNIDAD u
WHERE u.estado_operativo = 'alquilada'
  AND NOT EXISTS (
      SELECT 1 FROM DETALLE_CONTRATO dc
      JOIN CONTRATO c ON dc.CONTRATO_id_contrato = c.id_contrato
      WHERE dc.UNIDAD_id_unidad = u.id_unidad AND c.estado = 'activo'
  )
UNION ALL
SELECT 'Unidades con más de un mantenimiento en proceso', COUNT(*)
FROM (
    SELECT UNIDAD_id_unidad FROM MANTENIMIENTO
    WHERE estado = 'en proceso' GROUP BY UNIDAD_id_unidad HAVING COUNT(*) > 1
)
UNION ALL
SELECT 'Unidades en mantenimiento en proceso que NO están en estado en mantenimiento', COUNT(*)
FROM MANTENIMIENTO m
JOIN UNIDAD u ON m.UNIDAD_id_unidad = u.id_unidad
WHERE m.estado = 'en proceso' AND u.estado_operativo <> 'en mantenimiento'
UNION ALL
SELECT 'Unidades en contrato activo y mantenimiento en proceso simultáneamente', COUNT(*)
FROM DETALLE_CONTRATO dc
JOIN CONTRATO c ON dc.CONTRATO_id_contrato = c.id_contrato
JOIN MANTENIMIENTO m ON dc.UNIDAD_id_unidad = m.UNIDAD_id_unidad
WHERE c.estado = 'activo' AND m.estado = 'en proceso';

-- ============================================================================
-- V5. Verifica pagos dentro del importe contratado y devoluciones completas
-- Resultado esperado: inconsistencias = 0 en todas las reglas.
-- ============================================================================
WITH importes AS (
    SELECT c.id_contrato,
           c.estado,
           NVL(SUM(dc.tarifa_aplicada * GREATEST(c.fecha_prevista_devolucion - c.fecha_inicio, 1)), 0) AS importe_contratado
    FROM CONTRATO c
    LEFT JOIN DETALLE_CONTRATO dc ON c.id_contrato = dc.CONTRATO_id_contrato
    GROUP BY c.id_contrato, c.estado
),
abonos AS (
    SELECT CONTRATO_id_contrato AS id_contrato, NVL(SUM(monto), 0) AS total_pagado
    FROM PAGO
    GROUP BY CONTRATO_id_contrato
)
SELECT 'Contratos con pagos superiores al importe contratado' AS validacion, COUNT(*) AS inconsistencias
FROM importes i
JOIN abonos a ON i.id_contrato = a.id_contrato
WHERE a.total_pagado > i.importe_contratado
UNION ALL
SELECT 'Contratos anulados con pagos registrados', COUNT(*)
FROM CONTRATO c
JOIN PAGO p ON c.id_contrato = p.CONTRATO_id_contrato
WHERE c.estado = 'anulado'
UNION ALL
SELECT 'Contratos finalizados sin registro de devolución', COUNT(*)
FROM CONTRATO c
LEFT JOIN DEVOLUCION d ON c.id_contrato = d.CONTRATO_id_contrato
WHERE c.estado = 'finalizado' AND d.id_devolucion IS NULL
UNION ALL
SELECT 'Devoluciones incompletas (unidades inspeccionadas <> unidades contratadas)', COUNT(*)
FROM DEVOLUCION d
WHERE (SELECT COUNT(*) FROM DETALLE_CONTRATO dc WHERE dc.CONTRATO_id_contrato = d.CONTRATO_id_contrato)
   <> (SELECT COUNT(*) FROM INSPECCION i WHERE i.DEVOLUCION_id_devolucion = d.id_devolucion);