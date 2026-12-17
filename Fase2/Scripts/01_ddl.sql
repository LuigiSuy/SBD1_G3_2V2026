-- Generado por Oracle SQL Developer Data Modeler 24.3.1.351.0831
--   en:        2026-12-11 23:04:10 CST
--   sitio:      Oracle Database 11g
--   tipo:      Oracle Database 11g



-- predefined type, no DDL - MDSYS.SDO_GEOMETRY

-- predefined type, no DDL - XMLTYPE

CREATE TABLE CATEGORIA 
    ( 
     id_categoria VARCHAR2 (10 CHAR)  NOT NULL , 
     nombre       VARCHAR2 (100 CHAR)  NOT NULL 
    ) 
;

ALTER TABLE CATEGORIA 
    ADD CONSTRAINT CATEGORIA_PK PRIMARY KEY ( id_categoria ) ;

ALTER TABLE CATEGORIA 
    ADD CONSTRAINT CATEGORIA_nombre_UN UNIQUE ( nombre ) ;

CREATE TABLE CLIENTE 
    ( 
     id_cliente          VARCHAR2 (10 CHAR)  NOT NULL , 
     tipo_cliente        VARCHAR2 (20 CHAR)  NOT NULL , 
     tipo_documento      VARCHAR2 (20 CHAR)  NOT NULL , 
     numero_documento    VARCHAR2 (30 CHAR)  NOT NULL , 
     direccion           VARCHAR2 (200 CHAR)  NOT NULL , 
     telefono            VARCHAR2 (20 CHAR)  NOT NULL , 
     correo              VARCHAR2 (150 CHAR) , 
     nombre_razon_social VARCHAR2 (150)  NOT NULL 
    ) 
;

ALTER TABLE CLIENTE 
    ADD 
    CHECK (tipo_cliente IN ('individual', 'empresa')) 
;

ALTER TABLE CLIENTE 
    ADD CONSTRAINT CLIENTE_PK PRIMARY KEY ( id_cliente ) ;

ALTER TABLE CLIENTE 
    ADD CONSTRAINT UK_CLIENTE_DOC UNIQUE ( tipo_documento , numero_documento ) ;

CREATE TABLE CONTRATO 
    ( 
     id_contrato               VARCHAR2 (10 CHAR)  NOT NULL , 
     fecha_inicio              DATE  NOT NULL , 
     fecha_prevista_devolucion DATE  NOT NULL , 
     estado                    VARCHAR2 (20 CHAR) DEFAULT 'activo'  NOT NULL , 
     CLIENTE_id_cliente        VARCHAR2 (10 CHAR)  NOT NULL , 
     SUCURSAL_id_sucursal      VARCHAR2 (10 CHAR)  NOT NULL , 
     EMPLEADO_id_empleado      VARCHAR2 (10 CHAR)  NOT NULL 
    ) 
;

ALTER TABLE CONTRATO 
    ADD 
    CHECK (estado IN ('activo', 'finalizado', 'anulado')) 
;

ALTER TABLE CONTRATO 
    ADD CONSTRAINT CK_CONTRATO_FECHAS 
    CHECK (fecha_prevista_devolucion >= fecha_inicio)
;
ALTER TABLE CONTRATO 
    ADD CONSTRAINT CONTRATO_PK PRIMARY KEY ( id_contrato ) ;

CREATE TABLE DEPARTAMENTO 
    ( 
     id_departamento VARCHAR2 (10 CHAR)  NOT NULL , 
     nombre          VARCHAR2 (100 CHAR)  NOT NULL 
    ) 
;

ALTER TABLE DEPARTAMENTO 
    ADD CONSTRAINT DEPARTAMENTO_PK PRIMARY KEY ( id_departamento ) ;

ALTER TABLE DEPARTAMENTO 
    ADD CONSTRAINT DEPARTAMENTO_nombre_UN UNIQUE ( nombre ) ;

CREATE TABLE DETALLE_CONTRATO 
    ( 
     tarifa_aplicada      NUMBER (10,2)  NOT NULL , 
     CONTRATO_id_contrato VARCHAR2 (10 CHAR)  NOT NULL , 
     UNIDAD_id_unidad     VARCHAR2 (10 CHAR)  NOT NULL 
    ) 
;

ALTER TABLE DETALLE_CONTRATO 
    ADD 
    CHECK (tarifa_aplicada > 0) 
;

ALTER TABLE DETALLE_CONTRATO 
    ADD CONSTRAINT DETALLE_CONTRATO_PK PRIMARY KEY ( CONTRATO_id_contrato, UNIDAD_id_unidad ) ;

CREATE TABLE DEVOLUCION 
    ( 
     id_devolucion         VARCHAR2 (10 CHAR)  NOT NULL , 
     fecha_real_devolucion DATE  NOT NULL , 
     EMPLEADO_id_empleado  VARCHAR2 (10 CHAR)  NOT NULL , 
     CONTRATO_id_contrato  VARCHAR2 (10 CHAR)  NOT NULL 
    ) 
;
CREATE UNIQUE INDEX DEVOLUCION__IDX ON DEVOLUCION 
    ( 
     CONTRATO_id_contrato ASC 
    ) 
;

ALTER TABLE DEVOLUCION 
    ADD CONSTRAINT DEVOLUCION_PK PRIMARY KEY ( id_devolucion ) ;

CREATE TABLE EMPLEADO 
    ( 
     id_empleado          VARCHAR2 (10 CHAR)  NOT NULL , 
     nombre               VARCHAR2 (150 CHAR)  NOT NULL , 
     correo               VARCHAR2 (150 CHAR)  NOT NULL , 
     telefono             VARCHAR2 (20 CHAR)  NOT NULL , 
     fecha_contratacion   DATE  NOT NULL , 
     cargo                VARCHAR2 (80 CHAR)  NOT NULL , 
     SUCURSAL_id_sucursal VARCHAR2 (10 CHAR)  NOT NULL 
    ) 
;

ALTER TABLE EMPLEADO 
    ADD CONSTRAINT EMPLEADO_PK PRIMARY KEY ( id_empleado ) ;

ALTER TABLE EMPLEADO 
    ADD CONSTRAINT EMPLEADO_correo_UN UNIQUE ( correo ) ;

CREATE TABLE INSPECCION 
    ( 
     id_inspeccion            VARCHAR2 (10 CHAR)  NOT NULL , 
     condicion                VARCHAR2 (20 CHAR)  NOT NULL , 
     observaciones            VARCHAR2 (250 CHAR) , 
     DEVOLUCION_id_devolucion VARCHAR2 (10 CHAR)  NOT NULL , 
     UNIDAD_id_unidad         VARCHAR2 (10 CHAR)  NOT NULL 
    ) 
;

ALTER TABLE INSPECCION 
    ADD 
    CHECK (condicion IN ('buena', 'dañada')) 
;

ALTER TABLE INSPECCION 
    ADD CONSTRAINT INSPECCION_PK PRIMARY KEY ( id_inspeccion ) ;

ALTER TABLE INSPECCION 
    ADD CONSTRAINT UK_INSPECCION_DEV_UNI UNIQUE ( DEVOLUCION_id_devolucion , UNIDAD_id_unidad ) ;

CREATE TABLE MANTENIMIENTO 
    ( 
     id_mantenimiento         VARCHAR2 (10 CHAR)  NOT NULL , 
     tipo                     VARCHAR2 (20)  NOT NULL , 
     fecha_inicio             DATE  NOT NULL , 
     fecha_fin                DATE , 
     descripcion              VARCHAR2 (250 CHAR)  NOT NULL , 
     costo                    NUMBER (10,2) , 
     estado                   VARCHAR2 (35 CHAR) DEFAULT 'en proceso'  NOT NULL , 
     UNIDAD_id_unidad         VARCHAR2 (10 CHAR)  NOT NULL , 
     EMPLEADO_id_empleado     VARCHAR2 (10 CHAR)  NOT NULL , 
     INSPECCION_id_inspeccion VARCHAR2 (10 CHAR) 
    ) 
;

ALTER TABLE MANTENIMIENTO 
    ADD 
    CHECK (tipo IN ('preventivo', 'correctivo')) 
;

ALTER TABLE MANTENIMIENTO 
    ADD 
    CHECK (costo >= 0) 
;

ALTER TABLE MANTENIMIENTO 
    ADD 
    CHECK (estado IN ('en proceso', 'completado satisfactoriamente', 'completado sin éxito')) 
;
CREATE UNIQUE INDEX MANTENIMIENTO__IDX ON MANTENIMIENTO 
    ( 
     INSPECCION_id_inspeccion ASC 
    ) 
;

ALTER TABLE MANTENIMIENTO 
    ADD CONSTRAINT CK_MANT_FECHAS 
    CHECK (fecha_fin IS NULL OR fecha_fin >= fecha_inicio)
;
ALTER TABLE MANTENIMIENTO 
    ADD CONSTRAINT MANTENIMIENTO_PK PRIMARY KEY ( id_mantenimiento ) ;

CREATE TABLE MARCA 
    ( 
     id_marca VARCHAR2 (10 CHAR)  NOT NULL , 
     nombre   VARCHAR2 (100 CHAR)  NOT NULL 
    ) 
;

ALTER TABLE MARCA 
    ADD CONSTRAINT MARCA_PK PRIMARY KEY ( id_marca ) ;

ALTER TABLE MARCA 
    ADD CONSTRAINT MARCA_nombre_UN UNIQUE ( nombre ) ;

CREATE TABLE MODELO 
    ( 
     id_modelo              VARCHAR2 (10 CHAR)  NOT NULL , 
     nombre                 VARCHAR2 (100 CHAR)  NOT NULL , 
     descripcion            VARCHAR2 (250 CHAR)  NOT NULL , 
     tarifa_diaria          NUMBER (10,2)  NOT NULL , 
     CATEGORIA_id_categoria VARCHAR2 (10 CHAR)  NOT NULL , 
     MARCA_id_marca         VARCHAR2 (10 CHAR)  NOT NULL 
    ) 
;

ALTER TABLE MODELO 
    ADD 
    CHECK (tarifa_diaria > 0) 
;

ALTER TABLE MODELO 
    ADD CONSTRAINT MODELO_PK PRIMARY KEY ( id_modelo ) ;

CREATE TABLE MUNICIPIO 
    ( 
     id_municipio                 VARCHAR2 (10 CHAR)  NOT NULL , 
     nombre                       VARCHAR2 (100 CHAR)  NOT NULL , 
     DEPARTAMENTO_id_departamento VARCHAR2 (10 CHAR)  NOT NULL 
    ) 
;

ALTER TABLE MUNICIPIO 
    ADD CONSTRAINT MUNICIPIO_PK PRIMARY KEY ( id_municipio ) ;

ALTER TABLE MUNICIPIO 
    ADD CONSTRAINT UK_MUNICIPIO_DEPTO_NOMBRE UNIQUE ( DEPARTAMENTO_id_departamento , nombre ) ;

CREATE TABLE PAGO 
    ( 
     id_pago              VARCHAR2 (10 CHAR)  NOT NULL , 
     fecha_pago           DATE  NOT NULL , 
     monto                NUMBER (10,2)  NOT NULL , 
     metodo_pago          VARCHAR2 (30)  NOT NULL , 
     CONTRATO_id_contrato VARCHAR2 (10 CHAR)  NOT NULL 
    ) 
;

ALTER TABLE PAGO 
    ADD 
    CHECK (monto > 0) 
;

ALTER TABLE PAGO 
    ADD 
    CHECK (metodo_pago IN ('efectivo', 'tarjeta', 'transferencia bancaria')) 
;

ALTER TABLE PAGO 
    ADD CONSTRAINT PAGO_PK PRIMARY KEY ( id_pago ) ;

CREATE TABLE SUCURSAL 
    ( 
     id_sucursal            VARCHAR2 (10 CHAR)  NOT NULL , 
     nombre                 VARCHAR2 (100 CHAR)  NOT NULL , 
     direccion              VARCHAR2 (200 CHAR)  NOT NULL , 
     telefono               VARCHAR2 (20 CHAR)  NOT NULL , 
     MUNICIPIO_id_municipio VARCHAR2 (10 CHAR)  NOT NULL 
    ) 
;

ALTER TABLE SUCURSAL 
    ADD CONSTRAINT SUCURSAL_PK PRIMARY KEY ( id_sucursal ) ;

CREATE TABLE UNIDAD 
    ( 
     id_unidad            VARCHAR2 (10 CHAR)  NOT NULL , 
     numero_serie         VARCHAR2 (50 CHAR)  NOT NULL , 
     fecha_adquisicion    DATE  NOT NULL , 
     estado_operativo     VARCHAR2 (30) DEFAULT 'disponible'  NOT NULL , 
     MODELO_id_modelo     VARCHAR2 (10 CHAR)  NOT NULL , 
     SUCURSAL_id_sucursal VARCHAR2 (10 CHAR)  NOT NULL 
    ) 
;

ALTER TABLE UNIDAD 
    ADD 
    CHECK (estado_operativo IN ('disponible', 'alquilada', 'en mantenimiento', 'fuera de servicio')) 
;

ALTER TABLE UNIDAD 
    ADD CONSTRAINT UNIDAD_PK PRIMARY KEY ( id_unidad ) ;

ALTER TABLE UNIDAD 
    ADD CONSTRAINT UNIDAD_numero_serie_UN UNIQUE ( numero_serie ) ;

ALTER TABLE CONTRATO 
    ADD CONSTRAINT CONTRATO_CLIENTE_FK FOREIGN KEY 
    ( 
     CLIENTE_id_cliente
    ) 
    REFERENCES CLIENTE 
    ( 
     id_cliente
    ) 
;

ALTER TABLE CONTRATO 
    ADD CONSTRAINT CONTRATO_EMPLEADO_FK FOREIGN KEY 
    ( 
     EMPLEADO_id_empleado
    ) 
    REFERENCES EMPLEADO 
    ( 
     id_empleado
    ) 
;

ALTER TABLE CONTRATO 
    ADD CONSTRAINT CONTRATO_SUCURSAL_FK FOREIGN KEY 
    ( 
     SUCURSAL_id_sucursal
    ) 
    REFERENCES SUCURSAL 
    ( 
     id_sucursal
    ) 
;

ALTER TABLE DETALLE_CONTRATO 
    ADD CONSTRAINT DETALLE_CONTRATO_CONTRATO_FK FOREIGN KEY 
    ( 
     CONTRATO_id_contrato
    ) 
    REFERENCES CONTRATO 
    ( 
     id_contrato
    ) 
;

ALTER TABLE DETALLE_CONTRATO 
    ADD CONSTRAINT DETALLE_CONTRATO_UNIDAD_FK FOREIGN KEY 
    ( 
     UNIDAD_id_unidad
    ) 
    REFERENCES UNIDAD 
    ( 
     id_unidad
    ) 
;

ALTER TABLE DEVOLUCION 
    ADD CONSTRAINT DEVOLUCION_CONTRATO_FK FOREIGN KEY 
    ( 
     CONTRATO_id_contrato
    ) 
    REFERENCES CONTRATO 
    ( 
     id_contrato
    ) 
;

ALTER TABLE DEVOLUCION 
    ADD CONSTRAINT DEVOLUCION_EMPLEADO_FK FOREIGN KEY 
    ( 
     EMPLEADO_id_empleado
    ) 
    REFERENCES EMPLEADO 
    ( 
     id_empleado
    ) 
;

ALTER TABLE EMPLEADO 
    ADD CONSTRAINT EMPLEADO_SUCURSAL_FK FOREIGN KEY 
    ( 
     SUCURSAL_id_sucursal
    ) 
    REFERENCES SUCURSAL 
    ( 
     id_sucursal
    ) 
;

ALTER TABLE INSPECCION 
    ADD CONSTRAINT INSPECCION_DEVOLUCION_FK FOREIGN KEY 
    ( 
     DEVOLUCION_id_devolucion
    ) 
    REFERENCES DEVOLUCION 
    ( 
     id_devolucion
    ) 
;

ALTER TABLE INSPECCION 
    ADD CONSTRAINT INSPECCION_UNIDAD_FK FOREIGN KEY 
    ( 
     UNIDAD_id_unidad
    ) 
    REFERENCES UNIDAD 
    ( 
     id_unidad
    ) 
;

ALTER TABLE MANTENIMIENTO 
    ADD CONSTRAINT MANTENIMIENTO_EMPLEADO_FK FOREIGN KEY 
    ( 
     EMPLEADO_id_empleado
    ) 
    REFERENCES EMPLEADO 
    ( 
     id_empleado
    ) 
;

ALTER TABLE MANTENIMIENTO 
    ADD CONSTRAINT MANTENIMIENTO_INSPECCION_FK FOREIGN KEY 
    ( 
     INSPECCION_id_inspeccion
    ) 
    REFERENCES INSPECCION 
    ( 
     id_inspeccion
    ) 
;

ALTER TABLE MANTENIMIENTO 
    ADD CONSTRAINT MANTENIMIENTO_UNIDAD_FK FOREIGN KEY 
    ( 
     UNIDAD_id_unidad
    ) 
    REFERENCES UNIDAD 
    ( 
     id_unidad
    ) 
;

ALTER TABLE MODELO 
    ADD CONSTRAINT MODELO_CATEGORIA_FK FOREIGN KEY 
    ( 
     CATEGORIA_id_categoria
    ) 
    REFERENCES CATEGORIA 
    ( 
     id_categoria
    ) 
;

ALTER TABLE MODELO 
    ADD CONSTRAINT MODELO_MARCA_FK FOREIGN KEY 
    ( 
     MARCA_id_marca
    ) 
    REFERENCES MARCA 
    ( 
     id_marca
    ) 
;

ALTER TABLE MUNICIPIO 
    ADD CONSTRAINT MUNICIPIO_DEPARTAMENTO_FK FOREIGN KEY 
    ( 
     DEPARTAMENTO_id_departamento
    ) 
    REFERENCES DEPARTAMENTO 
    ( 
     id_departamento
    ) 
;

ALTER TABLE PAGO 
    ADD CONSTRAINT PAGO_CONTRATO_FK FOREIGN KEY 
    ( 
     CONTRATO_id_contrato
    ) 
    REFERENCES CONTRATO 
    ( 
     id_contrato
    ) 
;

ALTER TABLE SUCURSAL 
    ADD CONSTRAINT SUCURSAL_MUNICIPIO_FK FOREIGN KEY 
    ( 
     MUNICIPIO_id_municipio
    ) 
    REFERENCES MUNICIPIO 
    ( 
     id_municipio
    ) 
;

ALTER TABLE UNIDAD 
    ADD CONSTRAINT UNIDAD_MODELO_FK FOREIGN KEY 
    ( 
     MODELO_id_modelo
    ) 
    REFERENCES MODELO 
    ( 
     id_modelo
    ) 
;

ALTER TABLE UNIDAD 
    ADD CONSTRAINT UNIDAD_SUCURSAL_FK FOREIGN KEY 
    ( 
     SUCURSAL_id_sucursal
    ) 
    REFERENCES SUCURSAL 
    ( 
     id_sucursal
    ) 
;



-- Informe de Resumen de Oracle SQL Developer Data Modeler: 
-- 
-- CREATE TABLE                            15
-- CREATE INDEX                             2
-- ALTER TABLE                             56
-- CREATE VIEW                              0
-- ALTER VIEW                               0
-- CREATE PACKAGE                           0
-- CREATE PACKAGE BODY                      0
-- CREATE PROCEDURE                         0
-- CREATE FUNCTION                          0
-- CREATE TRIGGER                           0
-- ALTER TRIGGER                            0
-- CREATE COLLECTION TYPE                   0
-- CREATE STRUCTURED TYPE                   0
-- CREATE STRUCTURED TYPE BODY              0
-- CREATE CLUSTER                           0
-- CREATE CONTEXT                           0
-- CREATE DATABASE                          0
-- CREATE DIMENSION                         0
-- CREATE DIRECTORY                         0
-- CREATE DISK GROUP                        0
-- CREATE ROLE                              0
-- CREATE ROLLBACK SEGMENT                  0
-- CREATE SEQUENCE                          0
-- CREATE MATERIALIZED VIEW                 0
-- CREATE MATERIALIZED VIEW LOG             0
-- CREATE SYNONYM                           0
-- CREATE TABLESPACE                        0
-- CREATE USER                              0
-- 
-- DROP TABLESPACE                          0
-- DROP DATABASE                            0
-- 
-- REDACTION POLICY                         0
-- 
-- ORDS DROP SCHEMA                         0
-- ORDS ENABLE SCHEMA                       0
-- ORDS ENABLE OBJECT                       0
-- 
-- ERRORS                                   0
-- WARNINGS                                 0
