-- ============================================================================
-- Consulta 05: Demanda de maquinaria por modelo
-- Qué hace: Muestra qué modelos han sido alquilados, en cuántos contratos
--           distintos aparecen, cuántas veces se asignó una unidad de ese
--           modelo y cuántos días se acumularon en total.
-- ============================================================================
SELECT mo.id_modelo AS codigo_modelo,
       mo.nombre AS modelo,
       cat.nombre AS categoria,
       ma.nombre AS marca,
       -- Cuenta cuántos contratos únicos incluyeron este modelo
       COUNT(DISTINCT c.id_contrato) AS contratos_distintos,
       -- Cuenta el total de veces que se asignó una unidad de este modelo
       COUNT(dc.UNIDAD_id_unidad) AS total_asignaciones,
       -- Suma los días contratados por cada asignación (mínimo 1 día)
       SUM(GREATEST(c.fecha_prevista_devolucion - c.fecha_inicio, 1)) AS dias_contratados_acumulados
FROM DETALLE_CONTRATO dc
-- INNER JOIN para incluir únicamente modelos que sí tienen alquileres (demanda)
JOIN CONTRATO c ON dc.CONTRATO_id_contrato = c.id_contrato
JOIN UNIDAD u ON dc.UNIDAD_id_unidad = u.id_unidad
JOIN MODELO mo ON u.MODELO_id_modelo = mo.id_modelo
JOIN CATEGORIA cat ON mo.CATEGORIA_id_categoria = cat.id_categoria
JOIN MARCA ma ON mo.MARCA_id_marca = ma.id_marca
-- Excluye contratos anulados para no contar demanda falsa
WHERE c.estado <> 'anulado'
-- Agrupa los cálculos por cada modelo con su categoría y marca
GROUP BY mo.id_modelo, mo.nombre, cat.nombre, ma.nombre
-- Ordena de mayor a menor demanda (asignaciones y días)
ORDER BY total_asignaciones DESC, dias_contratados_acumulados DESC, TO_NUMBER(mo.id_modelo);