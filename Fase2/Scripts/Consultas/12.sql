-- Consulta 12: Clientes sin contratos no anulados y unidades nunca asignadas a contratos no anulados

-- Identifica los clientes que no tienen contratos activos no anulados y las 
-- unidades que nunca han sido asignadas a contratos activos no anulados.
-- Utiliza la clausula MINUS para comparar los clientes y unidades existentes 
-- con aquellos que tienen contratos activos, asegurando que solo se muestren 
-- los registros que cumplen con estas condiciones.

-- Los resultados se presentan en un formato unificado, mostrando el tipo de 
--registro (Cliente o Unidad), el codigo correspondiente y el nombre asociado, 
--ordenados por tipo de registro y código.

SELECT tipo_registro, codigo, nombre

-- selecciona las colimnas del resultado combinado
FROM (
    SELECT 'Cliente' AS tipo_registro,
           cl.id_cliente AS codigo,
           cl.nombre_razon_social AS nombre
    FROM CLIENTE cl
    WHERE cl.id_cliente IN (
        SELECT id_cliente FROM CLIENTE
        MINUS
        SELECT CLIENTE_id_cliente FROM CONTRATO WHERE estado <> 'anulado'
    )

-- Combina los resultados de clientes sin contratos activos 
-- con las unidades que nunca han sido asignadas a contratos activos, 
-- utilizando la clausula UNION ALL para mantener ambos conjuntos de 
-- resultados en un solo conjunto final.
-- La subconsulta para las unidades compara todas las unidades existentes 
-- con aquellas que han sido asignadas a contratos activos, asegurando que 
-- solo se muestren las unidades que nunca han sido asignadas.
    UNION ALL
    SELECT 'Unidad' AS tipo_registro,
           u.id_unidad AS codigo,
           mo.nombre AS nombre
    FROM UNIDAD u

-- Obtiene la información del modelo asociado a cada unidad para 
-- mostrar el nombre del modelo en los resultados.
    JOIN MODELO mo ON u.MODELO_id_modelo = mo.id_modelo

-- Filtra las unidades para incluir solo aquellas que nunca han 
-- sido asignadas a contratos activos (no anulados), utilizando 
-- la clausula MINUS para comparar todas las unidades con aquellas 
-- que han sido asignadas a contratos activos.
    WHERE u.id_unidad IN (
        SELECT id_unidad FROM UNIDAD
        MINUS
        SELECT dc.UNIDAD_id_unidad
        FROM DETALLE_CONTRATO dc

-- Asegura que solo se consideren las unidades que han sido asignadas a 
-- contratos activos (no anulados) al unir con la tabla CONTRATO y filtrar por estado.
        JOIN CONTRATO c ON dc.CONTRATO_id_contrato = c.id_contrato
        WHERE c.estado <> 'anulado'
    )
)
ORDER BY tipo_registro, TO_NUMBER(codigo);