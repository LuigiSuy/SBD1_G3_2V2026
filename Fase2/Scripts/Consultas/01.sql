-- Consulta 01: Directorio de maquinaria disponible
--
-- Explicación: Lista todas las unidades cuyo estado operativo es 'disponible',
-- mostrando su código, número de serie, modelo, marca, categoría, sucursal
-- y la tarifa diaria vigente del modelo. Se une la tabla UNIDAD con MODELO,
-- MARCA, CATEGORIA y SUCURSAL para obtener los nombres descriptivos en lugar
-- de solo los IDs. Se ordena por nombre de sucursal, nombre de categoría y
-- código de unidad numérico.

SELECT u.id_unidad AS codigo_unidad,
       u.numero_serie,
       mo.nombre AS modelo,
       ma.nombre AS marca,
       cat.nombre AS categoria,
       s.nombre AS sucursal,
       mo.tarifa_diaria AS tarifa_diaria_vigente
FROM UNIDAD u
JOIN MODELO mo ON u.MODELO_id_modelo = mo.id_modelo
JOIN MARCA ma ON mo.MARCA_id_marca = ma.id_marca
JOIN CATEGORIA cat ON mo.CATEGORIA_id_categoria = cat.id_categoria
JOIN SUCURSAL s ON u.SUCURSAL_id_sucursal = s.id_sucursal
WHERE u.estado_operativo = 'disponible'
ORDER BY s.nombre, cat.nombre, TO_NUMBER(u.id_unidad);