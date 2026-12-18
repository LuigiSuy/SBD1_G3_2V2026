-- Consulta 11: Modelos con demanda superior al promedio de su categoría (incluye modelos en cero)
WITH demanda_modelo AS (
    SELECT mo.id_modelo,
           mo.nombre AS modelo,
           cat.id_categoria,
           cat.nombre AS categoria,
           COUNT(c.id_contrato) AS cantidad_asignaciones
    FROM MODELO mo
    JOIN CATEGORIA cat ON mo.CATEGORIA_id_categoria = cat.id_categoria
    LEFT JOIN UNIDAD u ON mo.id_modelo = u.MODELO_id_modelo
    LEFT JOIN DETALLE_CONTRATO dc ON u.id_unidad = dc.UNIDAD_id_unidad
    LEFT JOIN CONTRATO c ON dc.CONTRATO_id_contrato = c.id_contrato AND c.estado <> 'anulado'
    GROUP BY mo.id_modelo, mo.nombre, cat.id_categoria, cat.nombre
)
SELECT dm.id_modelo AS codigo_modelo,
       dm.modelo,
       dm.categoria,
       dm.cantidad_asignaciones,
       ROUND((
           SELECT AVG(dm2.cantidad_asignaciones)
           FROM demanda_modelo dm2
           WHERE dm2.id_categoria = dm.id_categoria
       ), 2) AS promedio_categoria
FROM demanda_modelo dm
WHERE dm.cantidad_asignaciones > (
    SELECT AVG(dm2.cantidad_asignaciones)
    FROM demanda_modelo dm2
    WHERE dm2.id_categoria = dm.id_categoria
)
ORDER BY dm.categoria, dm.cantidad_asignaciones DESC, TO_NUMBER(dm.id_modelo);