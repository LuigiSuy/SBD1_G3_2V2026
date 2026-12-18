-- Consulta 10: Saldos pendientes mayores a cero (excluye anulados, incluye sin pagos)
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
WHERE (i.importe_contratado - NVL(a.total_abonado, 0)) > 0
ORDER BY saldo_pendiente DESC, TO_NUMBER(c.id_contrato);