-- Consulta 02: Alquileres activos y vencidos
-- Fecha de corte: 30 de noviembre de 2026
--
-- Explicación:
-- Esta consulta muestra únicamente los contratos con estado 'activo'.
-- Para cada uno se calcula cuántos días de retraso lleva respecto a la fecha
-- de corte (30/11/2026) usando GREATEST(... , 0): si la fecha prevista de
-- devolución ya pasó, devuelve los días transcurridos; si aún no vence o
-- vence justo hoy, devuelve 0.
-- La columna CONDICION usa un CASE para indicar si el contrato ya venció
-- ('Vencido') o si todavía está 'Dentro del plazo'.
-- Se une con CLIENTE para mostrar el nombre_razon_social en lugar del ID.
-- Finalmente se ordena por días de retraso descendente y luego por número
-- de contrato numérico.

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