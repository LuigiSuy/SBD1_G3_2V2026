-- Consulta 06: Ingresos mensuales por sucursal según fecha de pago (excluye anulados)
SELECT s.nombre AS sucursal,
       EXTRACT(YEAR FROM p.fecha_pago) AS anio,
       EXTRACT(MONTH FROM p.fecha_pago) AS mes,
       COUNT(p.id_pago) AS cantidad_pagos,
       SUM(p.monto) AS total_recibido_gtq
FROM PAGO p
JOIN CONTRATO c ON p.CONTRATO_id_contrato = c.id_contrato
JOIN SUCURSAL s ON c.SUCURSAL_id_sucursal = s.id_sucursal
WHERE c.estado <> 'anulado'
GROUP BY s.nombre, EXTRACT(YEAR FROM p.fecha_pago), EXTRACT(MONTH FROM p.fecha_pago)
ORDER BY s.nombre, anio, mes;