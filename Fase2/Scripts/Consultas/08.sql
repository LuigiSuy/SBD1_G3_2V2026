-- ============================================================================
-- Consulta 08: Costos de mantenimiento por categoría
-- Qué hace: Muestra cuántas intervenciones de mantenimiento se han completado
--           (con éxito o sin éxito) y su costo total por cada categoría de
--           maquinaria. Incluye categorías sin mantenimientos en 0.
-- ============================================================================
SELECT cat.nombre AS categoria,
       -- Cuenta solo las intervenciones completadas (0 si la categoría no tiene)
       COUNT(m.id_mantenimiento) AS intervenciones_completadas,
       -- Suma el costo total; NVL devuelve 0 cuando no hay intervenciones
       NVL(SUM(m.costo), 0) AS costo_total
FROM CATEGORIA cat
-- Se usan LEFT JOIN en cadena para no perder categorías sin modelos,
-- unidades o mantenimientos completados
LEFT JOIN MODELO mo ON cat.id_categoria = mo.CATEGORIA_id_categoria
LEFT JOIN UNIDAD u ON mo.id_modelo = u.MODELO_id_modelo
-- Filtra únicamente mantenimientos ya finalizados dentro del ON para
-- mantener en el resultado las categorías con 0 intervenciones
LEFT JOIN MANTENIMIENTO m
       ON u.id_unidad = m.UNIDAD_id_unidad
      AND m.estado IN ('completado satisfactoriamente', 'completado sin éxito')
-- Agrupa los resultados por categoría
GROUP BY cat.id_categoria, cat.nombre
-- Ordena de mayor a menor costo total y luego alfabéticamente
ORDER BY costo_total DESC, cat.nombre;