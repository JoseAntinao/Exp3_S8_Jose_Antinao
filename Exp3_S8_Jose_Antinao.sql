-- Semana 8: MiniMarket “Doña Marta”

-- Limpiar objetos existentes para permitir re-ejecución
DROP TABLE DETALLE_VENTA CASCADE CONSTRAINTS;
DROP TABLE PRODUCTO CASCADE CONSTRAINTS;
DROP TABLE PROVEEDOR CASCADE CONSTRAINTS;
DROP TABLE VENDEDOR CASCADE CONSTRAINTS;
DROP TABLE ADMINISTRATIVO CASCADE CONSTRAINTS;
DROP TABLE VENTA CASCADE CONSTRAINTS;
DROP TABLE EMPLEADO CASCADE CONSTRAINTS;
DROP TABLE COMUNA CASCADE CONSTRAINTS;
DROP TABLE REGION CASCADE CONSTRAINTS;
DROP TABLE MARCA CASCADE CONSTRAINTS;
DROP TABLE CATEGORIA CASCADE CONSTRAINTS;
DROP TABLE AFP CASCADE CONSTRAINTS;
DROP TABLE SALUD CASCADE CONSTRAINTS;
DROP TABLE MEDIO_PAGO CASCADE CONSTRAINTS;

-- Limpiar secuencias 
DROP SEQUENCE S_ID_SALUD;
DROP SEQUENCE S_ID_EMPLEADO;


-- Paso 1: CREACIÓN DE SECUENCIAS

-- SALUD: inicia en 2050, incrementa en 10
CREATE SEQUENCE S_ID_SALUD START WITH 2050 INCREMENT BY 10;
-- EMPLEADO: inicia en 750, incrementa en 3
CREATE SEQUENCE S_ID_EMPLEADO START WITH 750 INCREMENT BY 3;


-- Paso 1: CREACIÓN DE TABLAS (DDL)


-- TABLAS FUERTES Y BÁSICAS

-- 1. REGION
CREATE TABLE REGION (
    id_region NUMBER(4) CONSTRAINT REGION_PK PRIMARY KEY,
    nom_region VARCHAR2(255) NOT NULL
);

-- 2. AFP (Inicia en 210, incrementa en 6)
CREATE TABLE AFP (
    id_afp NUMBER(5) GENERATED ALWAYS AS IDENTITY START WITH 210 INCREMENT BY 6 CONSTRAINT AFP_PK PRIMARY KEY,
    nom_afp VARCHAR2(255) NOT NULL
);

-- 3. SALUD 
CREATE TABLE SALUD (
    id_salud NUMBER(5) CONSTRAINT SALUD_PK PRIMARY KEY,
    nom_salud VARCHAR2(40) NOT NULL
);

-- 4. MEDIO_PAGO
CREATE TABLE MEDIO_PAGO (
    id_mpago NUMBER(3) CONSTRAINT MEDIO_PAGO_PK PRIMARY KEY,
    nombre_mpago VARCHAR2(50) NOT NULL
);

-- 5. CATEGORIA
CREATE TABLE CATEGORIA (
    id_categoria NUMBER(3) CONSTRAINT CATEGORIA_PK PRIMARY KEY,
    nombre_categoria VARCHAR2(25) NOT NULL
);

-- 6. MARCA
CREATE TABLE MARCA (
    id_marca NUMBER(3) CONSTRAINT MARCA_PK PRIMARY KEY,
    nombre_marca VARCHAR2(25) NOT NULL
);

-- TABLAS CON DEPENDENCIAS

-- 7. COMUNA (FK a REGION)
CREATE TABLE COMUNA (
    id_comuna NUMBER(4) CONSTRAINT COMUNA_PK PRIMARY KEY,
    nom_comuna VARCHAR2(100) NOT NULL,
    cod_region NUMBER(4) NOT NULL CONSTRAINT COMUNA_FK_REGION REFERENCES REGION (id_region)
);

-- 8. EMPLEADO (FK a AFP y SALUD, usa SEQUENCE: S_ID_EMPLEADO)
CREATE TABLE EMPLEADO (
    id_empleado NUMBER(4) CONSTRAINT EMPLEADO_PK PRIMARY KEY,
    rut_empleado VARCHAR2(12) NOT NULL UNIQUE,
    nombre_empleado VARCHAR2(25) NOT NULL,
    apellido_paterno VARCHAR2(25) NOT NULL,
    apellido_materno VARCHAR2(25) NOT NULL,
    fecha_contratacion DATE,
    sueldo_base NUMBER(10) NOT NULL,
    bono_jefatura NUMBER(10),
    activo CHAR(1) DEFAULT 'S' NOT NULL,
    tipo_empleado VARCHAR2(25) NOT NULL,
    cod_empleado NUMBER(4), 
    cod_salud NUMBER(5) CONSTRAINT EMPLEADO_FK_SALUD REFERENCES SALUD (id_salud),
    cod_afp NUMBER(5) CONSTRAINT EMPLEADO_FK_AFP REFERENCES AFP (id_afp)
);
-- FK recursiva para jefatura
ALTER TABLE EMPLEADO ADD CONSTRAINT EMPLEADO_FK_EMPLEADO FOREIGN KEY (cod_empleado) REFERENCES EMPLEADO (id_empleado);

-- 9. ADMINISTRATIVO (FK a EMPLEADO)
CREATE TABLE ADMINISTRATIVO (
    id_empleado NUMBER(4) CONSTRAINT ADMINISTRATIVO_PK PRIMARY KEY,
    CONSTRAINT ADMINISTRATIVO_FK_EMPLEADO FOREIGN KEY (id_empleado) REFERENCES EMPLEADO (id_empleado)
);

-- 10. VENDEDOR (FK a EMPLEADO)
CREATE TABLE VENDEDOR (
    id_empleado NUMBER(4) CONSTRAINT VENDEDOR_PK PRIMARY KEY,
    comision_venta NUMBER(5,2),
    CONSTRAINT VENDEDOR_FK_EMPLEADO FOREIGN KEY (id_empleado) REFERENCES EMPLEADO (id_empleado)
);

-- 11. VENTA (FK a EMPLEADO y MEDIO_PAGO, Inicia en 5050, incrementa en 3)
CREATE TABLE VENTA (
    id_venta NUMBER(4) GENERATED ALWAYS AS IDENTITY START WITH 5050 INCREMENT BY 3 CONSTRAINT VENTA_PK PRIMARY KEY,
    fecha_venta DATE NOT NULL,
    total_venta NUMBER(10) NOT NULL,
    cod_mpago NUMBER(3) NOT NULL CONSTRAINT VENTA_FK_MEDIO_PAGO REFERENCES MEDIO_PAGO (id_mpago),
    cod_empleado NUMBER(4) CONSTRAINT VENTA_FK_EMPLEADO REFERENCES EMPLEADO (id_empleado)
);

-- 12. PROVEEDOR (FK a COMUNA)
CREATE TABLE PROVEEDOR (
    id_proveedor NUMBER(5) CONSTRAINT PROVEEDOR_PK PRIMARY KEY,
    rut_proveedor VARCHAR2(10) NOT NULL,
    nombre_proveedor VARCHAR2(150) NOT NULL,
    telefono VARCHAR2(10),
    email VARCHAR2(200),
    direccion VARCHAR2(200),
    cod_comuna NUMBER(4) NOT NULL CONSTRAINT PROVEEDOR_FK_COMUNA REFERENCES COMUNA (id_comuna)
);

-- 13. PRODUCTO (FK a MARCA, CATEGORIA, PROVEEDOR)
CREATE TABLE PRODUCTO (
    id_producto NUMBER(5) CONSTRAINT PRODUCTO_PK PRIMARY KEY,
    nombre_producto VARCHAR2(100) NOT NULL,
    origen_nacional CHAR(1),
    precio_unitario NUMBER(5) NOT NULL,
    stock_minimo NUMBER(5) NOT NULL,
    activo CHAR(1) DEFAULT 'S' NOT NULL,
    cod_marca NUMBER(3) NOT NULL CONSTRAINT PRODUCTO_FK_MARCA REFERENCES MARCA (id_marca),
    cod_categoria NUMBER(3) NOT NULL CONSTRAINT PRODUCTO_FK_CATEGORIA REFERENCES CATEGORIA (id_categoria),
    cod_proveedor NUMBER(5) NOT NULL CONSTRAINT PRODUCTO_FK_PROVEEDOR REFERENCES PROVEEDOR (id_proveedor)
);

-- 14. DETALLE_VENTA (PK compuesta, FK a VENTA y PRODUCTO)
CREATE TABLE DETALLE_VENTA (
    cod_venta NUMBER(4) NOT NULL CONSTRAINT DETALLE_VENTA_FK_VENTA REFERENCES VENTA (id_venta),
    cod_producto NUMBER(5) NOT NULL CONSTRAINT DETALLE_VENTA_FK_PRODUCTO REFERENCES PRODUCTO (id_producto),
    cantidad NUMBER(6) NOT NULL,
    
    CONSTRAINT DETALLE_VENTA_PK PRIMARY KEY (cod_venta, cod_producto)
);


-- Paso 2: MODIFICACIÓN DEL MODELO (CHECK y UNIQUE)


-- EMPLEADO: sueldo_base >= $400.000
ALTER TABLE EMPLEADO ADD CONSTRAINT CHK_SUELDO_BASE CHECK (sueldo_base >= 400000);

-- VENDEDOR: comision_venta entre 0 y 0.25
ALTER TABLE VENDEDOR ADD CONSTRAINT CHK_COMISION_VENTA CHECK (comision_venta BETWEEN 0 AND 0.25);

-- PRODUCTO: stock_minimo debe ser >= 3
ALTER TABLE PRODUCTO ADD CONSTRAINT CHK_STOCK_MINIMO CHECK (stock_minimo >= 3);

-- PROVEEDOR: email debe ser UNIQUE
ALTER TABLE PROVEEDOR ADD CONSTRAINT UN_PROVEEDOR_EMAIL UNIQUE (email);

-- MARCA: nombre_marca debe ser UNIQUE
ALTER TABLE MARCA ADD CONSTRAINT UN_MARCA_NOMBRE UNIQUE (nombre_marca);

-- DETALLE_VENTA: cantidad debe ser > 1
ALTER TABLE DETALLE_VENTA ADD CONSTRAINT CHK_CANTIDAD_VENTA CHECK (cantidad > 1);


-- Paso 3: POBLAMIENTO DEL MODELO


-- 1. SALUD 
INSERT INTO SALUD (id_salud, nom_salud) VALUES (S_ID_SALUD.NEXTVAL, 'Fonasa');
INSERT INTO SALUD (id_salud, nom_salud) VALUES (S_ID_SALUD.NEXTVAL, 'Isapre Colmena');
INSERT INTO SALUD (id_salud, nom_salud) VALUES (S_ID_SALUD.NEXTVAL, 'Isapre Banmédica');
INSERT INTO SALUD (id_salud, nom_salud) VALUES (S_ID_SALUD.NEXTVAL, 'Isapre Cruz Blanca');

-- 2. AFP 
INSERT INTO AFP (nom_afp) VALUES ('AFP Habitat'); 
INSERT INTO AFP (nom_afp) VALUES ('AFP Cuprum'); 
INSERT INTO AFP (nom_afp) VALUES ('AFP Provida'); 
INSERT INTO AFP (nom_afp) VALUES ('AFP PlanVital');

-- 3. MEDIO_PAGO
INSERT INTO MEDIO_PAGO (id_mpago, nombre_mpago) VALUES (11, 'Efectivo');
INSERT INTO MEDIO_PAGO (id_mpago, nombre_mpago) VALUES (12, 'Tarjeta Débito');
INSERT INTO MEDIO_PAGO (id_mpago, nombre_mpago) VALUES (13, 'Tarjeta Crédito');
INSERT INTO MEDIO_PAGO (id_mpago, nombre_mpago) VALUES (14, 'Cheque');

-- 4. REGION
INSERT INTO REGION (id_region, nom_region) VALUES (1, 'Región Metropolitana');
INSERT INTO REGION (id_region, nom_region) VALUES (2, 'Valparaíso');
INSERT INTO REGION (id_region, nom_region) VALUES (3, 'Biobío');
INSERT INTO REGION (id_region, nom_region) VALUES (4, 'Los Lagos');

-- 5. COMUNA (Datos de ejemplo)
INSERT INTO COMUNA (id_comuna, nom_comuna, cod_region) VALUES (1001, 'Santiago', 1);
INSERT INTO COMUNA (id_comuna, nom_comuna, cod_region) VALUES (2001, 'Viña del Mar', 2);

-- 6. EMPLEADO 
-- Se insertan 10 empleados, con las ID asignadas por la secuencia: 750, 753, 756, etc
INSERT INTO EMPLEADO (id_empleado, rut_empleado, nombre_empleado, apellido_paterno, apellido_materno, fecha_contratacion, sueldo_base, bono_jefatura, activo, tipo_empleado, cod_empleado, cod_salud, cod_afp) 
VALUES (S_ID_EMPLEADO.NEXTVAL, '758111111-1', 'Marcela', 'González', 'Pérez', TO_DATE('15-03-2022', 'DD-MM-YYYY'), 950000, 80000, 'S', 'Administrativo', NULL, 2050, 210);
INSERT INTO EMPLEADO (id_empleado, rut_empleado, nombre_empleado, apellido_paterno, apellido_materno, fecha_contratacion, sueldo_base, bono_jefatura, activo, tipo_empleado, cod_empleado, cod_salud, cod_afp) 
VALUES (S_ID_EMPLEADO.NEXTVAL, '753222222-2', 'José', 'Muñoz', 'Ramírez', TO_DATE('18-07-2021', 'DD-MM-YYYY'), 900000, 75000, 'S', 'Administrativo', NULL, 2060, 216);
INSERT INTO EMPLEADO (id_empleado, rut_empleado, nombre_empleado, apellido_paterno, apellido_materno, fecha_contratacion, sueldo_base, bono_jefatura, activo, tipo_empleado, cod_empleado, cod_salud, cod_afp) 
VALUES (S_ID_EMPLEADO.NEXTVAL, '756333333-3', 'Verónica', 'Soto', 'Alarcón', TO_DATE('05-01-2020', 'DD-MM-YYYY'), 880000, 70000, 'S', 'Vendedor', NULL, 2060, 228);
INSERT INTO EMPLEADO (id_empleado, rut_empleado, nombre_empleado, apellido_paterno, apellido_materno, fecha_contratacion, sueldo_base, bono_jefatura, activo, tipo_empleado, cod_empleado, cod_salud, cod_afp) 
VALUES (S_ID_EMPLEADO.NEXTVAL, '759444444-4', 'Luis', 'Reyes', 'Fuentes', TO_DATE('01-04-2023', 'DD-MM-YYYY'), 560000, NULL, 'S', 'Vendedor', 750, 2070, 228);
INSERT INTO EMPLEADO (id_empleado, rut_empleado, nombre_empleado, apellido_paterno, apellido_materno, fecha_contratacion, sueldo_base, bono_jefatura, activo, tipo_empleado, cod_empleado, cod_salud, cod_afp) 
VALUES (S_ID_EMPLEADO.NEXTVAL, '762555555-5', 'Claudia', 'Fernández', 'Lagos', TO_DATE('15-04-2023', 'DD-MM-YYYY'), 600000, NULL, 'S', 'Vendedor', 753, 2070, 216);
INSERT INTO EMPLEADO (id_empleado, rut_empleado, nombre_empleado, apellido_paterno, apellido_materno, fecha_contratacion, sueldo_base, bono_jefatura, activo, tipo_empleado, cod_empleado, cod_salud, cod_afp) 
VALUES (S_ID_EMPLEADO.NEXTVAL, '765666666-6', 'Carlos', 'Navarro', 'Vega', TO_DATE('01-05-2023', 'DD-MM-YYYY'), 610000, NULL, 'S', 'Administrativo', 753, 2060, 210);
INSERT INTO EMPLEADO (id_empleado, rut_empleado, nombre_empleado, apellido_paterno, apellido_materno, fecha_contratacion, sueldo_base, bono_jefatura, activo, tipo_empleado, cod_empleado, cod_salud, cod_afp) 
VALUES (S_ID_EMPLEADO.NEXTVAL, '768777777-7', 'Javiera', 'Pino', 'Rojas', TO_DATE('10-05-2023', 'DD-MM-YYYY'), 650000, NULL, 'S', 'Administrativo', 750, 2050, 210);
INSERT INTO EMPLEADO (id_empleado, rut_empleado, nombre_empleado, apellido_paterno, apellido_materno, fecha_contratacion, sueldo_base, bono_jefatura, activo, tipo_empleado, cod_empleado, cod_salud, cod_afp) 
VALUES (S_ID_EMPLEADO.NEXTVAL, '771888888-8', 'Diego', 'Mella', 'Contreras', TO_DATE('12-05-2023', 'DD-MM-YYYY'), 620000, NULL, 'S', 'Vendedor', 753, 2070, 228);
INSERT INTO EMPLEADO (id_empleado, rut_empleado, nombre_empleado, apellido_paterno, apellido_materno, fecha_contratacion, sueldo_base, bono_jefatura, activo, tipo_empleado, cod_empleado, cod_salud, cod_afp) 
VALUES (S_ID_EMPLEADO.NEXTVAL, '774999999-9', 'Fernanda', 'Salas', 'Herrera', TO_DATE('18-05-2023', 'DD-MM-YYYY'), 570000, NULL, 'S', 'Vendedor', 753, 2070, 228);
INSERT INTO EMPLEADO (id_empleado, rut_empleado, nombre_empleado, apellido_paterno, apellido_materno, fecha_contratacion, sueldo_base, bono_jefatura, activo, tipo_empleado, cod_empleado, cod_salud, cod_afp) 
VALUES (S_ID_EMPLEADO.NEXTVAL, '777101010-0', 'Tomás', 'Vidal', 'Espinoza', TO_DATE('01-06-2023', 'DD-MM-YYYY'), 530000, NULL, 'S', 'Vendedor', NULL, 2050, 222);

-- Poblar tablas de Subtipo (Administrativo y Vendedor)
INSERT INTO ADMINISTRATIVO (id_empleado) VALUES (750); -- Marcela
INSERT INTO ADMINISTRATIVO (id_empleado) VALUES (753); -- José
INSERT INTO ADMINISTRATIVO (id_empleado) VALUES (765); -- Carlos
INSERT INTO ADMINISTRATIVO (id_empleado) VALUES (768); -- Javiera

INSERT INTO VENDEDOR (id_empleado, comision_venta) VALUES (756, 0.20); -- Verónica
INSERT INTO VENDEDOR (id_empleado, comision_venta) VALUES (759, 0.15); -- Luis
INSERT INTO VENDEDOR (id_empleado, comision_venta) VALUES (762, 0.25); -- Claudia
INSERT INTO VENDEDOR (id_empleado, comision_venta) VALUES (771, 0.10); -- Diego
INSERT INTO VENDEDOR (id_empleado, comision_venta) VALUES (774, 0.20); -- Fernanda
INSERT INTO VENDEDOR (id_empleado, comision_venta) VALUES (777, 0.15); -- Tomás

-- 7. VENTA 
INSERT INTO VENTA (fecha_venta, total_venta, cod_mpago, cod_empleado) 
VALUES (TO_DATE('12-05-2023', 'DD-MM-YYYY'), 225990, 12, 771); 

INSERT INTO VENTA (fecha_venta, total_venta, cod_mpago, cod_empleado) 
VALUES (TO_DATE('23-10-2023', 'DD-MM-YYYY'), 524990, 13, 777); 

INSERT INTO VENTA (fecha_venta, total_venta, cod_mpago, cod_empleado) 
VALUES (TO_DATE('17-02-2023', 'DD-MM-YYYY'), 466990, 11, 759); 


-- PASO 4: RECUPERACIÓN DE DATOS 

-- INFORME 1: Sueldo Total Estimado de Empleados Activos con Bono
SELECT
    e.id_empleado AS IDENTIFICADOR,
    e.nombre_empleado || ' ' || e.apellido_paterno || ' ' || e.apellido_materno AS "NOMBRE COMPLETO",
    e.sueldo_base AS SALARIO,
    e.bono_jefatura AS BONIFICACION,
    (e.sueldo_base + e.bono_jefatura) AS "SALARIO SIMULADO"
FROM
    EMPLEADO e
WHERE
    e.activo = 'S' -- Solo empleados activos
    AND e.bono_jefatura IS NOT NULL -- Que tienen bono
ORDER BY
    "SALARIO SIMULADO" DESC, -- Ordena por salario simulado descendente
    e.apellido_paterno DESC; -- Desempate por apellido paterno descendente

---

-- INFORME 2: Rango Salarial Medio con Aumento del 8%
SELECT
    e.nombre_empleado || ' ' || e.apellido_paterno || ' ' || e.apellido_materno AS EMPLEADO,
    e.sueldo_base AS SUELDO,
    ROUND(e.sueldo_base * 0.08) AS "POSIBLE AUMENTO",
    ROUND(e.sueldo_base * 1.08) AS "SUELDO SIMULADO"
FROM
    EMPLEADO e
WHERE
    e.sueldo_base BETWEEN 550000 AND 800000 -- Sueldo entre 550.000 y 800.000 
ORDER BY
    e.sueldo_base ASC; -- Ordena por sueldo base ascendente

COMMIT;