-- Consulta 07: Desempeño de empleados (excluye anulados, incluye empleados sin contratos)
SELECT e.id_empleado AS codigo_empleado,
       e.nombre AS empleado,
       e.cargo,
       s.nombre AS sucursal,
       COUNT(DISTINCT c.id_contrato) AS contratos_atendidos,
       NVL(SUM(dc.tarifa_aplicada * GREATEST(c.fecha_prevista_devolucion - c.fecha_inicio, 1)), 0) AS monto_contratado_total
FROM EMPLEADO e
JOIN SUCURSAL s ON e.SUCURSAL_id_sucursal = s.id_sucursal
LEFT JOIN CONTRATO c ON e.id_empleado = c.EMPLEADO_id_empleado AND c.estado <> 'anulado'
LEFT JOIN DETALLE_CONTRATO dc ON c.id_contrato = dc.CONTRATO_id_contrato
GROUP BY e.id_empleado, e.nombre, e.cargo, s.nombre
ORDER BY monto_contratado_total DESC, TO_NUMBER(e.id_empleado);