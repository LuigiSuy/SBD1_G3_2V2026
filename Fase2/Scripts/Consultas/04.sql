-- Consulta 04: Disponibilidad de maquinaria por sucursal (incluye sucursales sin unidades)
SELECT s.id_sucursal AS codigo_sucursal,
       s.nombre AS sucursal,
       COUNT(u.id_unidad) AS total_unidades,
       SUM(CASE WHEN u.estado_operativo = 'disponible' THEN 1 ELSE 0 END) AS disponibles,
       SUM(CASE WHEN u.estado_operativo = 'alquilada' THEN 1 ELSE 0 END) AS alquiladas,
       SUM(CASE WHEN u.estado_operativo = 'en mantenimiento' THEN 1 ELSE 0 END) AS en_mantenimiento,
       SUM(CASE WHEN u.estado_operativo = 'fuera de servicio' THEN 1 ELSE 0 END) AS fuera_de_servicio
FROM SUCURSAL s
LEFT JOIN UNIDAD u ON s.id_sucursal = u.SUCURSAL_id_sucursal
GROUP BY s.id_sucursal, s.nombre
ORDER BY TO_NUMBER(s.id_sucursal);