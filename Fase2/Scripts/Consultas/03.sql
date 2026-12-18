-- Consulta 03: Duración de alquileres (excluye anulados)
--
-- Explicación:
-- Esta consulta lista todos los contratos cuyo estado NO sea 'anulado'.
-- Calcula los días contratados restando la fecha_inicio a la
-- fecha_prevista_devolucion. Se usa GREATEST(..., 1) para garantizar que un
-- contrato de un mismo día (inicio = devolución prevista) cuente como mínimo
-- 1 día y nunca como 0.
-- Luego clasifica la duración con un CASE:
--   - Corto: de 1 a 3 días
--   - Medio: de 4 a 7 días
--   - Largo: 8 días o más
-- Finalmente ordena por número de contrato numérico.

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