-- Consulta 05: Demanda de maquinaria por modelo (excluye anulados, solo con demanda)
SELECT mo.id_modelo AS codigo_modelo,
       mo.nombre AS modelo,
       cat.nombre AS categoria,
       ma.nombre AS marca,
       COUNT(DISTINCT c.id_contrato) AS contratos_distintos,
       COUNT(dc.UNIDAD_id_unidad) AS total_asignaciones,
       SUM(GREATEST(c.fecha_prevista_devolucion - c.fecha_inicio, 1)) AS dias_contratados_acumulados
FROM DETALLE_CONTRATO dc
JOIN CONTRATO c ON dc.CONTRATO_id_contrato = c.id_contrato
JOIN UNIDAD u ON dc.UNIDAD_id_unidad = u.id_unidad
JOIN MODELO mo ON u.MODELO_id_modelo = mo.id_modelo
JOIN CATEGORIA cat ON mo.CATEGORIA_id_categoria = cat.id_categoria
JOIN MARCA ma ON mo.MARCA_id_marca = ma.id_marca
WHERE c.estado <> 'anulado'
GROUP BY mo.id_modelo, mo.nombre, cat.nombre, ma.nombre
ORDER BY total_asignaciones DESC, dias_contratados_acumulados DESC, TO_NUMBER(mo.id_modelo);