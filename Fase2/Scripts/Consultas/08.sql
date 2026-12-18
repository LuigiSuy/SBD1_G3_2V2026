-- Consulta 08: Costos de mantenimiento completado por categoría (incluye categorías en cero)
SELECT cat.nombre AS categoria,
       COUNT(m.id_mantenimiento) AS intervenciones_completadas,
       NVL(SUM(m.costo), 0) AS costo_total
FROM CATEGORIA cat
LEFT JOIN MODELO mo ON cat.id_categoria = mo.CATEGORIA_id_categoria
LEFT JOIN UNIDAD u ON mo.id_modelo = u.MODELO_id_modelo
LEFT JOIN MANTENIMIENTO m
       ON u.id_unidad = m.UNIDAD_id_unidad
      AND m.estado IN ('completado satisfactoriamente', 'completado sin éxito')
GROUP BY cat.id_categoria, cat.nombre
ORDER BY costo_total DESC, cat.nombre;