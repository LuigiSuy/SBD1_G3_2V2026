-- Consulta 12: Clientes sin contratos no anulados y unidades nunca asignadas a contratos no anulados
SELECT tipo_registro, codigo, nombre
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
    UNION ALL
    SELECT 'Unidad' AS tipo_registro,
           u.id_unidad AS codigo,
           mo.nombre AS nombre
    FROM UNIDAD u
    JOIN MODELO mo ON u.MODELO_id_modelo = mo.id_modelo
    WHERE u.id_unidad IN (
        SELECT id_unidad FROM UNIDAD
        MINUS
        SELECT dc.UNIDAD_id_unidad
        FROM DETALLE_CONTRATO dc
        JOIN CONTRATO c ON dc.CONTRATO_id_contrato = c.id_contrato
        WHERE c.estado <> 'anulado'
    )
)
ORDER BY tipo_registro, TO_NUMBER(codigo);