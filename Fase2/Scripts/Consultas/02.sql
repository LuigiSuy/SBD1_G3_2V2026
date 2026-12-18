-- Consulta 02: Alquileres activos y vencidos (fecha de corte: 2026-11-30)
SELECT c.id_contrato AS numero_contrato,
       cl.nombre_razon_social AS cliente,
       c.fecha_prevista_devolucion,
       GREATEST(DATE '2026-11-30' - c.fecha_prevista_devolucion, 0) AS dias_retraso,
       CASE
           WHEN DATE '2026-11-30' > c.fecha_prevista_devolucion THEN 'Vencido'
           ELSE 'Dentro del plazo'
       END AS condicion
FROM CONTRATO c
JOIN CLIENTE cl ON c.CLIENTE_id_cliente = cl.id_cliente
WHERE c.estado = 'activo'
ORDER BY dias_retraso DESC, TO_NUMBER(c.id_contrato);