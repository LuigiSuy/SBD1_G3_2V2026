-- ============================================================================
-- PROYECTO MAQUIRENT GT - FASE 1
-- Script: 02_pruebas.sql
-- Descripción: 5 Pruebas Positivas (P1-P5) y 5 Pruebas Negativas (N1-N5)
-- ============================================================================

-- ============================================================================
-- PRUEBAS POSITIVAS (Deben ejecutarse sin errores)
-- ============================================================================

-- P1. Inserta ubicación (Departamento, Municipio) y Sucursal válidas
INSERT INTO DEPARTAMENTO (id_departamento, nombre)
VALUES ('DEP-01', 'Guatemala');

INSERT INTO MUNICIPIO (id_municipio, nombre, DEPARTAMENTO_id_departamento)
VALUES ('MUN-01', 'Mixco', 'DEP-01');

INSERT INTO SUCURSAL (id_sucursal, nombre, direccion, telefono, MUNICIPIO_id_municipio)
VALUES ('SUC-01', 'Sucursal Central Mixco', 'Calzada Roosevelt Km 14.5', '2222-1111', 'MUN-01');

-- P2. Inserta Empleado y Cliente válidos
INSERT INTO EMPLEADO (id_empleado, nombre, correo, telefono, fecha_contratacion, cargo, SUCURSAL_id_sucursal)
VALUES ('EMP-01', 'Carlos Mendoza', 'cmendoza@maquirent.gt', '5511-2233', DATE '2025-01-15', 'Asesor de Ventas', 'SUC-01');

INSERT INTO CLIENTE (id_cliente, tipo_cliente, tipo_documento, numero_documento, nombre_razon_social, direccion, telefono, correo)
VALUES ('CLI-01', 'Empresa', 'NIT', '1234567-8', 'Constructora del Valle S.A.', 'Zona 11, Guatemala', '2333-4455', 'compras@delvalle.gt');

INSERT INTO CLIENTE (id_cliente, tipo_cliente, tipo_documento, numero_documento, nombre_razon_social, direccion, telefono, correo)
VALUES ('CLI-09', 'Empresa', 'NIT', '1234566-8', 'Constructora del Valle S.A.', 'Zona 11, Guatemala', '2433-4455', 'compras@delvalle.gt');



-- P3. Inserta Catálogo (Categoría, Marca, Modelo) y Unidad válidos
INSERT INTO CATEGORIA (id_categoria, nombre)
VALUES ('CAT-01', 'Excavación');

INSERT INTO CATEGORIA (id_categoria, nombre)
VALUES ('CAT-02', 'KIWI-EXCABADORA');

INSERT INTO CATEGORIA (id_categoria, nombre)
VALUES ('CAT-03', 'KIWI-PULIDORA');

SELECT * FROM CATEGORIA;

SELECT * FROM CLIENTE;

INSERT INTO MARCA (id_marca, nombre)
VALUES ('MAR-01', 'Caterpillar');

INSERT INTO MODELO (id_modelo, nombre, descripcion, tarifa_diaria, CATEGORIA_id_categoria, MARCA_id_marca)
VALUES ('MOD-01', '301.7 CR', 'Miniexcavadora hidráulica compacta', 850.00, 'CAT-01', 'MAR-01');

INSERT INTO UNIDAD (id_unidad, numero_serie, fecha_adquisicion, estado_operativo, MODELO_id_modelo, SUCURSAL_id_sucursal)
VALUES ('UNI-01', 'CAT-SN-9001', DATE '2024-06-10', 'Disponible', 'MOD-01', 'SUC-01');

-- P4. Inserta Contrato y Detalle de Contrato válidos
INSERT INTO CONTRATO (id_contrato, fecha_inicio, fecha_prevista_devolucion, estado, CLIENTE_id_cliente, SUCURSAL_id_sucursal, EMPLEADO_id_empleado)
VALUES ('CON-01', DATE '2026-12-03', DATE '2026-12-10', 'Activo', 'CLI-01', 'SUC-01', 'EMP-01');

INSERT INTO DETALLE_CONTRATO (tarifa_aplicada, CONTRATO_id_contrato, UNIDAD_id_unidad)
VALUES (850.00, 'CON-01', 'UNI-01');

-- P5. Inserta un Pago válido asociado a un alquiler
INSERT INTO PAGO (id_pago, fecha_pago, monto, metodo_pago, CONTRATO_id_contrato)
VALUES ('PAG-01', DATE '2026-12-03', 2500.00, 'Transferencia', 'CON-01');

COMMIT;

-- ============================================================================
-- PRUEBAS NEGATIVAS (Deben ser rechazadas por Oracle con el error indicado)
-- ============================================================================

-- N1. Rechaza una PK duplicada
-- Error esperado: ORA-00001: unique constraint (DEPARTAMENTO_PK) violated
INSERT INTO DEPARTAMENTO (id_departamento, nombre)
VALUES ('DEP-01', 'Sacatepéquez');

-- N2. Rechaza una FK sin registro padre
-- Error esperado: ORA-02291: integrity constraint (SUCURSAL_MUNICIPIO_FK) violated - parent key not found
INSERT INTO SUCURSAL (id_sucursal, nombre, direccion, telefono, MUNICIPIO_id_municipio)
VALUES ('SUC-99', 'Sucursal Fantasma', 'Zona 1', '2200-0000', 'MUN-999');

-- N3. Rechaza un número de serie duplicado (UNIQUE en UNIDAD)
-- Error esperado: ORA-00001: unique constraint (UNIDAD_numero_serie_UN) violated
INSERT INTO UNIDAD (id_unidad, numero_serie, fecha_adquisicion, estado_operativo, MODELO_id_modelo, SUCURSAL_id_sucursal)
VALUES ('UNI-02', 'CAT-SN-9001', DATE '2025-02-01', 'Disponible', 'MOD-01', 'SUC-01');

-- N4. Rechaza un valor nulo en atributo obligatorio (NOT NULL en CLIENTE.nombre_razon_social)
-- Error esperado: ORA-01400: cannot insert NULL into ("CLIENTE"."NOMBRE_RAZON_SOCIAL")
INSERT INTO CLIENTE (id_cliente, tipo_cliente, tipo_documento, numero_documento, nombre_razon_social, direccion, telefono, correo)
VALUES ('CLI-02', 'Individual', 'DPI', '2345678900101', NULL, 'Zona 7, Mixco', '5500-9988', NULL);

INSERT INTO CLIENTE (id_cliente, tipo_cliente, tipo_documento, numero_documento, nombre_razon_social, direccion, telefono, correo)
VALUES ('CLI-02', 'Individual', 'DPI', '2345678900101', NULL, 'Zona 7, Mixco', '5500-9988', NULL);

INSERT INTO CLIENTE (id_cliente, tipo_cliente, tipo_documento, numero_documento, nombre_razon_social, direccion, telefono, correo)
VALUES ('CLI-02', 'Individual', 'DPI', '23456789001', NULL, 'Zona 7, Mixco', '5500-9988', NULL);

-- N5. Rechaza un monto de pago no positivo (CHECK en PAGO.monto > 0)
-- Error esperado: ORA-02290: check constraint violated
INSERT INTO PAGO (id_pago, fecha_pago, monto, metodo_pago, CONTRATO_id_contrato)
VALUES ('PAG-02', DATE '2026-12-04', -150.00, 'Efectivo', 'CON-01');

