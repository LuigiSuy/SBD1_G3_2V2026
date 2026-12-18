-- Consulta 03: Duración de alquileres (excluye anulados)
SELECT c.id_contrato AS numero_contrato,
       c.fecha_inicio,
       c.fecha_prevista_devolucion,
       GREATEST(c.fecha_prevista_devolucion - c.fecha_inicio, 1) AS dias_contratados,
       CASE
           WHEN GREATEST(c.fecha_prevista_devolucion - c.fecha_inicio, 1) <= 3 THEN 'Corto'
           WHEN GREATEST(c.fecha_prevista_devolucion - c.fecha_inicio, 1) <= 7 THEN 'Medio'
           ELSE 'Largo'
       END AS clasificacion
FROM CONTRATO c
WHERE c.estado <> 'anulado'
ORDER BY TO_NUMBER(c.id_contrato);