-- ============================================================================
-- PROYECTO MAQUIRENT GT - FASE 2
-- Script: 04_vistas.sql
-- Descripción: Vistas reutilizables basadas en las consultas 04, 05 y 10
-- ============================================================================

-- 1. Vista de disponibilidad por sucursal (Reporte 04)
CREATE OR REPLACE VIEW vw_disponibilidad_sucursal AS
SELECT s.id_sucursal AS codigo_sucursal,
       s.nombre AS sucursal,
       COUNT(u.id_unidad) AS total_unidades,
       SUM(CASE WHEN u.estado_operativo = 'disponible' THEN 1 ELSE 0 END) AS disponibles,
       SUM(CASE WHEN u.estado_operativo = 'alquilada' THEN 1 ELSE 0 END) AS alquiladas,
       SUM(CASE WHEN u.estado_operativo = 'en mantenimiento' THEN 1 ELSE 0 END) AS en_mantenimiento,
       SUM(CASE WHEN u.estado_operativo = 'fuera de servicio' THEN 1 ELSE 0 END) AS fuera_de_servicio
FROM SUCURSAL s
LEFT JOIN UNIDAD u ON s.id_sucursal = u.SUCURSAL_id_sucursal
GROUP BY s.id_sucursal, s.nombre;

-- 2. Vista de equipos con mayor demanda (Reporte 05)
CREATE OR REPLACE VIEW vw_equipos_mayor_demanda AS
SELECT mo.id_modelo AS codigo_modelo,
       mo.nombre AS modelo,
       cat.nombre AS categoria,
       ma.nombre AS marca,
       COUNT(DISTINCT c.id_contrato) AS contratos_distintos,
       COUNT(dc.UNIDAD_id_unidad) AS total_asignaciones,
       SUM(GREATEST(c.fecha_prevista_devolucion - c.fecha_inicio, 1)) AS dias_contratados_acumulados
FROM DETALLE_CONTRATO dc
JOIN CONTRATO c ON dc.CONTRATO_id_contrato = c.id_contrato
JOIN UNIDAD u ON dc.UNIDAD_id_unidad = u.id_unidad
JOIN MODELO mo ON u.MODELO_id_modelo = mo.id_modelo
JOIN CATEGORIA cat ON mo.CATEGORIA_id_categoria = cat.id_categoria
JOIN MARCA ma ON mo.MARCA_id_marca = ma.id_marca
WHERE c.estado <> 'anulado'
GROUP BY mo.id_modelo, mo.nombre, cat.nombre, ma.nombre;

-- 3. Vista de saldos pendientes (Reporte 10)
CREATE OR REPLACE VIEW vw_saldos_pendientes AS
WITH importes AS (
    SELECT c.id_contrato,
           NVL(SUM(dc.tarifa_aplicada * GREATEST(c.fecha_prevista_devolucion - c.fecha_inicio, 1)), 0) AS importe_contratado
    FROM CONTRATO c
    LEFT JOIN DETALLE_CONTRATO dc ON c.id_contrato = dc.CONTRATO_id_contrato
    WHERE c.estado <> 'anulado'
    GROUP BY c.id_contrato
),
abonos AS (
    SELECT p.CONTRATO_id_contrato AS id_contrato,
           NVL(SUM(p.monto), 0) AS total_abonado
    FROM PAGO p
    GROUP BY p.CONTRATO_id_contrato
)
SELECT c.id_contrato AS numero_contrato,
       cl.nombre_razon_social AS cliente,
       c.estado,
       i.importe_contratado,
       NVL(a.total_abonado, 0) AS total_abonado,
       (i.importe_contratado - NVL(a.total_abonado, 0)) AS saldo_pendiente
FROM CONTRATO c
JOIN CLIENTE cl ON c.CLIENTE_id_cliente = cl.id_cliente
JOIN importes i ON c.id_contrato = i.id_contrato
LEFT JOIN abonos a ON c.id_contrato = a.id_contrato
WHERE (i.importe_contratado - NVL(a.total_abonado, 0)) > 0;