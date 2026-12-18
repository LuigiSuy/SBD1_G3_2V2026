-- Consulta 11: Modelos con demanda superior al promedio de su categoria (incluye modelos en cero)

-- Muestra los modelos que tienen una demanda superior al promedio de su categoria,
-- incluyendo informacion sobre el modelo, la categoria y la cantidad de asignaciones.

-- Excluye los modelos que no tienen asignaciones y calcula el promedio de asignaciones por categoria,
-- asegurando que solo se muestren aquellos modelos cuya demanda sea superior al promedio de su

WITH demanda_modelo AS (
    SELECT mo.id_modelo,
           mo.nombre AS modelo,
           cat.id_categoria,
           cat.nombre AS categoria,

-- Calcula la cantidad de asignaciones de cada modelo contando los contratos asociados a las unidades del modelo,
-- asegurando que solo se incluyan aquellos contratos que no esten anulados.
           COUNT(c.id_contrato) AS cantidad_asignaciones
    FROM MODELO mo

-- Obtiene la informacion de la categoria del modelo
    JOIN CATEGORIA cat ON mo.CATEGORIA_id_categoria = cat.id_categoria

-- Conserva las unidades asociadas a cada modelo para contar las asignaciones
    LEFT JOIN UNIDAD u ON mo.id_modelo = u.MODELO_id_modelo

-- Unimos las tablas de detalle de contrato y contrato para contar las asignaciones de cada modelo,
    LEFT JOIN DETALLE_CONTRATO dc ON u.id_unidad = dc.UNIDAD_id_unidad

-- obtiene la informacion del contrato asociado a cada detalle de contrato, 
-- asegurando que solo se incluyan aquellos contratos que no esten anulados.
-- conserva los modelos que no tienen asignaciones (cantidad_asignaciones = 0) 
-- para incluirlos en el análisis de demanda.
    LEFT JOIN CONTRATO c ON dc.CONTRATO_id_contrato = c.id_contrato AND c.estado <> 'anulado'
    GROUP BY mo.id_modelo, mo.nombre, cat.id_categoria, cat.nombre
)

-- Selecciona los modelos cuya cantidad de asignaciones es mayor al promedio de asignaciones de su categoria,
-- incluyendo informacion sobre el modelo, la categoria y la cantidad de asignaciones.

SELECT dm.id_modelo AS codigo_modelo,
       dm.modelo,
       dm.categoria,
       dm.cantidad_asignaciones,
       ROUND((
           SELECT AVG(dm2.cantidad_asignaciones)
           FROM demanda_modelo dm2
           WHERE dm2.id_categoria = dm.id_categoria
       ), 2) AS promedio_categoria

-- Ordena los resultados por categoria, cantidad de asignaciones y código de modelo,
-- asegurando que los modelos con mayor demanda dentro de su categoria se muestren primero.
FROM demanda_modelo dm
WHERE dm.cantidad_asignaciones > (
    SELECT AVG(dm2.cantidad_asignaciones)
    FROM demanda_modelo dm2
    WHERE dm2.id_categoria = dm.id_categoria
)
ORDER BY dm.categoria, dm.cantidad_asignaciones DESC, TO_NUMBER(dm.id_modelo);