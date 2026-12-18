-- Verificar Vista 1 (debe coincidir con Consulta 04)
SELECT *
FROM vw_disponibilidad_sucursal
ORDER BY TO_NUMBER(codigo_sucursal);

-- Verificar Vista 2 (debe coincidir con Consulta 05)
SELECT *
FROM vw_equipos_mayor_demanda
ORDER BY total_asignaciones DESC, dias_contratados_acumulados DESC, TO_NUMBER(codigo_modelo);

-- Verificar Vista 3 (debe coincidir con Consulta 10)
SELECT *
FROM vw_saldos_pendientes
ORDER BY saldo_pendiente DESC, TO_NUMBER(numero_contrato);