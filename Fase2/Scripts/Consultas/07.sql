-- ============================================================================
-- Consulta 07: Desempeño de empleados
-- Qué hace: Muestra cuántos contratos válidos ha gestionado cada empleado y
--           el monto total contratado que generó. Incluye a los empleados
--           que aún no tienen contratos con totales en 0.
-- ============================================================================
SELECT e.id_empleado AS codigo_empleado,
       e.nombre AS empleado,
       e.cargo,
       s.nombre AS sucursal,
       -- Cuenta contratos distintos atendidos (0 si no tiene ninguno)
       COUNT(DISTINCT c.id_contrato) AS contratos_atendidos,
       -- Calcula el monto total usando tarifa histórica * días (mínimo 1 día);
       -- NVL convierte NULL en 0 para empleados sin contratos
       NVL(SUM(dc.tarifa_aplicada * GREATEST(c.fecha_prevista_devolucion - c.fecha_inicio, 1)), 0) AS monto_contratado_total
FROM EMPLEADO e
-- Une cada empleado con su sucursal asignada
JOIN SUCURSAL s ON e.SUCURSAL_id_sucursal = s.id_sucursal
-- LEFT JOIN para conservar empleados sin contratos; el filtro <> 'anulado' va
-- en el ON para no perder empleados que solo tengan contratos anulados o ninguno
LEFT JOIN CONTRATO c ON e.id_empleado = c.EMPLEADO_id_empleado AND c.estado <> 'anulado'
-- Trae el detalle de unidades para calcular el importe contratado
LEFT JOIN DETALLE_CONTRATO dc ON c.id_contrato = dc.CONTRATO_id_contrato
-- Agrupa los totales por cada empleado
GROUP BY e.id_empleado, e.nombre, e.cargo, s.nombre
-- Ordena del empleado con mayor monto contratado al menor
ORDER BY monto_contratado_total DESC, TO_NUMBER(e.id_empleado);