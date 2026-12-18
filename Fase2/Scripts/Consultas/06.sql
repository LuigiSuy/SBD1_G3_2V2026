-- ============================================================================
-- Consulta 06: Ingresos mensuales por sucursal
-- Qué hace: Calcula cuántos pagos se recibieron y cuánto dinero ingresó en
--           quetzales cada mes, separado por sucursal y año, según la fecha
--           en que se realizó el pago.
-- ============================================================================
SELECT s.nombre AS sucursal,
       -- Extrae el año y el mes directamente de la fecha del pago
       EXTRACT(YEAR FROM p.fecha_pago) AS anio,
       EXTRACT(MONTH FROM p.fecha_pago) AS mes,
       -- Cuenta la cantidad de abonos recibidos en ese mes
       COUNT(p.id_pago) AS cantidad_pagos,
       -- Suma el monto total cobrado en quetzales
       SUM(p.monto) AS total_recibido_gtq
FROM PAGO p
-- Une cada pago con su contrato y con la sucursal que lo emitió
JOIN CONTRATO c ON p.CONTRATO_id_contrato = c.id_contrato
JOIN SUCURSAL s ON c.SUCURSAL_id_sucursal = s.id_sucursal
-- Excluye contratos anulados por regla de negocio
WHERE c.estado <> 'anulado'
-- Agrupa los pagos por sucursal, año y mes
GROUP BY s.nombre, EXTRACT(YEAR FROM p.fecha_pago), EXTRACT(MONTH FROM p.fecha_pago)
-- Ordena alfabéticamente por sucursal y cronológicamente por año y mes
ORDER BY s.nombre, anio, mes;