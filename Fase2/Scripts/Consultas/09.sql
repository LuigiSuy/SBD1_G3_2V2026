-- Consulta 09: Historial de contratos por cliente (excluye anulados, conserva sin devoluciones)
-- Muestra el historial de contratos por cliente, 
-- incluyendo informacion sobre la sucursal, 
-- fechas de inicio y devolucion, 
-- estado del contrato y el importe contratado.

SELECT cl.nombre_razon_social AS cliente,
       c.id_contrato AS numero_contrato,
       s.nombre AS sucursal,
       c.fecha_inicio,
       c.fecha_prevista_devolucion,
       dv.fecha_real_devolucion,
       c.estado,

-- Calcula el importe contratado multiplicando 
-- la tarifa aplicada por la cantidad de días 
-- entre la fecha prevista de devoluciones y la fecha de inicio, 
-- asegurando que sea al menos 1 día.

       NVL(SUM(dc.tarifa_aplicada * GREATEST(c.fecha_prevista_devolucion - c.fecha_inicio, 1)), 0) AS importe_contratado
FROM CONTRATO c
JOIN CLIENTE cl ON c.CLIENTE_id_cliente = cl.id_cliente
JOIN SUCURSAL s ON c.SUCURSAL_id_sucursal = s.id_sucursal
LEFT JOIN DEVOLUCION dv ON c.id_contrato = dv.CONTRATO_id_contrato
LEFT JOIN DETALLE_CONTRATO dc ON c.id_contrato = dc.CONTRATO_id_contrato
WHERE c.estado <> 'anulado'

-- Ordena los resultados por cliente, 
-- fecha de inicio y número de contrato,
-- asegurando que los contratos sin devoluciones se incluyan en el historial.
GROUP BY cl.nombre_razon_social, c.id_contrato, s.nombre,
         c.fecha_inicio, c.fecha_prevista_devolucion, dv.fecha_real_devolucion, c.estado
ORDER BY cl.nombre_razon_social, c.fecha_inicio, TO_NUMBER(c.id_contrato);