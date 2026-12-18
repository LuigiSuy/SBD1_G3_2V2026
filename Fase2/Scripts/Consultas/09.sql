-- Consulta 09: Historial de contratos por cliente (excluye anulados, conserva sin devolución)
SELECT cl.nombre_razon_social AS cliente,
       c.id_contrato AS numero_contrato,
       s.nombre AS sucursal,
       c.fecha_inicio,
       c.fecha_prevista_devolucion,
       dv.fecha_real_devolucion,
       c.estado,
       NVL(SUM(dc.tarifa_aplicada * GREATEST(c.fecha_prevista_devolucion - c.fecha_inicio, 1)), 0) AS importe_contratado
FROM CONTRATO c
JOIN CLIENTE cl ON c.CLIENTE_id_cliente = cl.id_cliente
JOIN SUCURSAL s ON c.SUCURSAL_id_sucursal = s.id_sucursal
LEFT JOIN DEVOLUCION dv ON c.id_contrato = dv.CONTRATO_id_contrato
LEFT JOIN DETALLE_CONTRATO dc ON c.id_contrato = dc.CONTRATO_id_contrato
WHERE c.estado <> 'anulado'
GROUP BY cl.nombre_razon_social, c.id_contrato, s.nombre,
         c.fecha_inicio, c.fecha_prevista_devolucion, dv.fecha_real_devolucion, c.estado
ORDER BY cl.nombre_razon_social, c.fecha_inicio, TO_NUMBER(c.id_contrato);