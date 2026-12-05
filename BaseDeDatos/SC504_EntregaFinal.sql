-- ====================================================================================================
-- SC-504 Lenguajes de Base de Datos - Proyecto integrador - Grupo 3 - ENTREGA FINAL
-- Tienda de regalos personalizados (Oracle Autonomous Database, esquema PROYECTO_SC504)
-- Script unico: tablas, datos, vistas, PAQUETES (CRUD, funciones y reportes con cursor), TRIGGERS y consultas con REGEXP.
-- Ejecutar conectado como PROYECTO_SC504 con "Run Script" (F5) de SQL Developer, de arriba hacia abajo.
-- Regla de arquitectura: la logica de negocio vive en la base; Java solo llama paquetes (SimpleJdbcCall).
-- Codigos de error de los paquetes (los lee la app): -20001 duplicado | -20002 no existe | -20003 tiene hijos
--   -20004 padre inexistente | -20005 parametros invalidos | -20006 regla de negocio | -20999 error inesperado
-- Codigos de los triggers: -20101 a -20107 (tablas 1 a 3) y -20111 a -20118 (tablas 4 a 6).
-- ====================================================================================================

SET SERVEROUTPUT ON;  -- muestra en pantalla lo que imprime DBMS_OUTPUT

-- ====================================================================================================
-- PARTE 1. SECUENCIAS Y TABLAS
-- ====================================================================================================
-- Secuencias: generan los ids autoincrementales (uso: nombre_secuencia.NEXTVAL)
CREATE SEQUENCE seq_rol              START WITH 1 INCREMENT BY 1;     -- secuencia seq_rol: genera los ids (empieza en 1 y sube de 1 en 1)
CREATE SEQUENCE seq_usuario          START WITH 1 INCREMENT BY 1;     -- secuencia seq_usuario: genera los ids (empieza en 1 y sube de 1 en 1)
CREATE SEQUENCE seq_categoria        START WITH 1 INCREMENT BY 1;     -- secuencia seq_categoria: genera los ids (empieza en 1 y sube de 1 en 1)
CREATE SEQUENCE seq_producto         START WITH 1 INCREMENT BY 1;     -- secuencia seq_producto: genera los ids (empieza en 1 y sube de 1 en 1)
CREATE SEQUENCE seq_estado_pedido    START WITH 1 INCREMENT BY 1;     -- secuencia seq_estado_pedido: genera los ids (empieza en 1 y sube de 1 en 1)
CREATE SEQUENCE seq_tamano           START WITH 1 INCREMENT BY 1;     -- secuencia seq_tamano: genera los ids (empieza en 1 y sube de 1 en 1)
CREATE SEQUENCE seq_material         START WITH 1 INCREMENT BY 1;     -- secuencia seq_material: genera los ids (empieza en 1 y sube de 1 en 1)
CREATE SEQUENCE seq_producto_tamano  START WITH 1 INCREMENT BY 1;     -- secuencia seq_producto_tamano: genera los ids (empieza en 1 y sube de 1 en 1)
CREATE SEQUENCE seq_direccion_envio  START WITH 1 INCREMENT BY 1;     -- secuencia seq_direccion_envio: genera los ids (empieza en 1 y sube de 1 en 1)
CREATE SEQUENCE seq_pedido           START WITH 1 INCREMENT BY 1;     -- secuencia seq_pedido: genera los ids (empieza en 1 y sube de 1 en 1)
CREATE SEQUENCE seq_detalle_pedido   START WITH 1 INCREMENT BY 1;     -- secuencia seq_detalle_pedido: genera los ids (empieza en 1 y sube de 1 en 1)
CREATE SEQUENCE seq_factura          START WITH 1 INCREMENT BY 1;     -- secuencia seq_factura: genera los ids (empieza en 1 y sube de 1 en 1)
CREATE SEQUENCE seq_mensaje_contacto START WITH 1 INCREMENT BY 1;     -- secuencia seq_mensaje_contacto: genera los ids (empieza en 1 y sube de 1 en 1)

-- Tablas, de las independientes a las dependientes

-- rol: catalogo de roles del sistema (ADMIN, CLIENTE)
CREATE TABLE rol (                                                    -- crea la tabla rol
    id_rol      NUMBER(10)    NOT NULL,                               -- columna id_rol (numero, obligatorio)
    nombre_rol  VARCHAR2(50)  NOT NULL,                               -- columna nombre_rol (texto, obligatorio)
    CONSTRAINT pk_rol        PRIMARY KEY (id_rol),                    -- llave primaria (id_rol): identifica cada fila
    CONSTRAINT uq_rol_nombre UNIQUE (nombre_rol)                      -- valor unico (nombre_rol): no se puede repetir
);                                                                    -- fin de la tabla

-- usuario: cuentas registradas
CREATE TABLE usuario (                                                -- crea la tabla usuario
    id_usuario      NUMBER(10)    NOT NULL,                           -- columna id_usuario (numero, obligatorio)
    nombre          VARCHAR2(100) NOT NULL,                           -- columna nombre (texto, obligatorio)
    correo          VARCHAR2(150) NOT NULL,                           -- columna correo (texto, obligatorio)
    contrasena      VARCHAR2(255) NOT NULL,                           -- columna contrasena (texto, obligatorio)
    fecha_registro  DATE          DEFAULT SYSDATE NOT NULL,           -- columna fecha_registro (fecha, obligatorio, por defecto SYSDATE)
    CONSTRAINT pk_usuario        PRIMARY KEY (id_usuario),            -- llave primaria (id_usuario): identifica cada fila
    CONSTRAINT uq_usuario_correo UNIQUE (correo)                      -- valor unico (correo): no se puede repetir
);                                                                    -- fin de la tabla

-- usuario_rol: relacion muchos a muchos entre usuario y rol
CREATE TABLE usuario_rol (                                            -- crea la tabla usuario_rol
    id_usuario  NUMBER(10) NOT NULL,                                  -- columna id_usuario (numero, obligatorio)
    id_rol      NUMBER(10) NOT NULL,                                  -- columna id_rol (numero, obligatorio)
    CONSTRAINT pk_usuario_rol         PRIMARY KEY (id_usuario, id_rol),  -- llave primaria (id_usuario, id_rol): identifica cada fila
    CONSTRAINT fk_usuario_rol_usuario FOREIGN KEY (id_usuario) REFERENCES usuario (id_usuario),  -- llave foranea (id_usuario) hacia la tabla usuario
    CONSTRAINT fk_usuario_rol_rol     FOREIGN KEY (id_rol)     REFERENCES rol (id_rol)  -- llave foranea (id_rol) hacia la tabla rol
);                                                                    -- fin de la tabla

-- categoria: clasificacion de productos (Hogar, Bodas, Regalos...)
CREATE TABLE categoria (                                              -- crea la tabla categoria
    id_categoria      NUMBER(10)    NOT NULL,                         -- columna id_categoria (numero, obligatorio)
    nombre_categoria  VARCHAR2(100) NOT NULL,                         -- columna nombre_categoria (texto, obligatorio)
    descripcion       VARCHAR2(500),                                  -- columna descripcion (texto)
    CONSTRAINT pk_categoria        PRIMARY KEY (id_categoria),        -- llave primaria (id_categoria): identifica cada fila
    CONSTRAINT uq_categoria_nombre UNIQUE (nombre_categoria)          -- valor unico (nombre_categoria): no se puede repetir
);                                                                    -- fin de la tabla

-- producto: informacion basica del catalogo
CREATE TABLE producto (                                               -- crea la tabla producto
    id_producto      NUMBER(10)    NOT NULL,                          -- columna id_producto (numero, obligatorio)
    id_categoria     NUMBER(10)    NOT NULL,                          -- columna id_categoria (numero, obligatorio)
    nombre_producto  VARCHAR2(150) NOT NULL,                          -- columna nombre_producto (texto, obligatorio)
    descripcion      VARCHAR2(1000),                                  -- columna descripcion (texto)
    precio_base      NUMBER(10,2)  NOT NULL,                          -- columna precio_base (numero, obligatorio)
    imagen_url       VARCHAR2(500),                                   -- columna imagen_url (texto)
    CONSTRAINT pk_producto           PRIMARY KEY (id_producto),       -- llave primaria (id_producto): identifica cada fila
    CONSTRAINT fk_producto_categoria FOREIGN KEY (id_categoria) REFERENCES categoria (id_categoria),  -- llave foranea (id_categoria) hacia la tabla categoria
    CONSTRAINT ck_producto_precio    CHECK (precio_base >= 0)         -- regla CHECK: (precio_base >= 0)
);                                                                    -- fin de la tabla

-- estado_pedido: catalogo de estados (sustituye el texto libre)
CREATE TABLE estado_pedido (                                          -- crea la tabla estado_pedido
    id_estado      NUMBER(10)   NOT NULL,                             -- columna id_estado (numero, obligatorio)
    nombre_estado  VARCHAR2(50) NOT NULL,                             -- columna nombre_estado (texto, obligatorio)
    CONSTRAINT pk_estado_pedido        PRIMARY KEY (id_estado),       -- llave primaria (id_estado): identifica cada fila
    CONSTRAINT uq_estado_pedido_nombre UNIQUE (nombre_estado)         -- valor unico (nombre_estado): no se puede repetir
);                                                                    -- fin de la tabla

-- tamano: catalogo de dimensiones disponibles
CREATE TABLE tamano (                                                 -- crea la tabla tamano
    id_tamano           NUMBER(10)   NOT NULL,                        -- columna id_tamano (numero, obligatorio)
    descripcion_tamano  VARCHAR2(100) NOT NULL,                       -- columna descripcion_tamano (texto, obligatorio)
    CONSTRAINT pk_tamano        PRIMARY KEY (id_tamano),              -- llave primaria (id_tamano): identifica cada fila
    CONSTRAINT uq_tamano_descr  UNIQUE (descripcion_tamano)           -- valor unico (descripcion_tamano): no se puede repetir
);                                                                    -- fin de la tabla

-- material: catalogo de materiales (madera, acrilico, cristal...)
CREATE TABLE material (                                               -- crea la tabla material
    id_material      NUMBER(10)   NOT NULL,                           -- columna id_material (numero, obligatorio)
    nombre_material  VARCHAR2(100) NOT NULL,                          -- columna nombre_material (texto, obligatorio)
    CONSTRAINT pk_material        PRIMARY KEY (id_material),          -- llave primaria (id_material): identifica cada fila
    CONSTRAINT uq_material_nombre UNIQUE (nombre_material)            -- valor unico (nombre_material): no se puede repetir
);                                                                    -- fin de la tabla

-- producto_tamano: tamanos de cada producto con ajuste de precio
CREATE TABLE producto_tamano (                                        -- crea la tabla producto_tamano
    id_producto_tamano  NUMBER(10)   NOT NULL,                        -- columna id_producto_tamano (numero, obligatorio)
    id_producto         NUMBER(10)   NOT NULL,                        -- columna id_producto (numero, obligatorio)
    id_tamano           NUMBER(10)   NOT NULL,                        -- columna id_tamano (numero, obligatorio)
    ajuste_precio       NUMBER(10,2) DEFAULT 0 NOT NULL,              -- columna ajuste_precio (numero, obligatorio, por defecto 0)
    CONSTRAINT pk_producto_tamano          PRIMARY KEY (id_producto_tamano),  -- llave primaria (id_producto_tamano): identifica cada fila
    CONSTRAINT fk_producto_tamano_producto FOREIGN KEY (id_producto) REFERENCES producto (id_producto),  -- llave foranea (id_producto) hacia la tabla producto
    CONSTRAINT fk_producto_tamano_tamano   FOREIGN KEY (id_tamano)   REFERENCES tamano (id_tamano),  -- llave foranea (id_tamano) hacia la tabla tamano
    CONSTRAINT uq_producto_tamano          UNIQUE (id_producto, id_tamano)  -- valor unico (id_producto, id_tamano): no se puede repetir
);                                                                    -- fin de la tabla

-- producto_material: materiales permitidos por producto
CREATE TABLE producto_material (                                      -- crea la tabla producto_material
    id_producto  NUMBER(10) NOT NULL,                                 -- columna id_producto (numero, obligatorio)
    id_material  NUMBER(10) NOT NULL,                                 -- columna id_material (numero, obligatorio)
    CONSTRAINT pk_producto_material          PRIMARY KEY (id_producto, id_material),  -- llave primaria (id_producto, id_material): identifica cada fila
    CONSTRAINT fk_producto_material_producto FOREIGN KEY (id_producto) REFERENCES producto (id_producto),  -- llave foranea (id_producto) hacia la tabla producto
    CONSTRAINT fk_producto_material_material FOREIGN KEY (id_material) REFERENCES material (id_material)  -- llave foranea (id_material) hacia la tabla material
);                                                                    -- fin de la tabla

-- direccion_envio: direcciones registradas por cada cliente
CREATE TABLE direccion_envio (                                        -- crea la tabla direccion_envio
    id_direccion   NUMBER(10)    NOT NULL,                            -- columna id_direccion (numero, obligatorio)
    id_usuario     NUMBER(10)    NOT NULL,                            -- columna id_usuario (numero, obligatorio)
    provincia      VARCHAR2(50)  NOT NULL,                            -- columna provincia (texto, obligatorio)
    canton         VARCHAR2(50)  NOT NULL,                            -- columna canton (texto, obligatorio)
    distrito       VARCHAR2(50)  NOT NULL,                            -- columna distrito (texto, obligatorio)
    senas_exactas  VARCHAR2(300) NOT NULL,                            -- columna senas_exactas (texto, obligatorio)
    codigo_postal  VARCHAR2(10),                                      -- columna codigo_postal (texto)
    CONSTRAINT pk_direccion_envio         PRIMARY KEY (id_direccion), -- llave primaria (id_direccion): identifica cada fila
    CONSTRAINT fk_direccion_envio_usuario FOREIGN KEY (id_usuario) REFERENCES usuario (id_usuario)  -- llave foranea (id_usuario) hacia la tabla usuario
);                                                                    -- fin de la tabla

-- pedido: orden de compra confirmada
CREATE TABLE pedido (                                                 -- crea la tabla pedido
    id_pedido     NUMBER(10)   NOT NULL,                              -- columna id_pedido (numero, obligatorio)
    id_usuario    NUMBER(10)   NOT NULL,                              -- columna id_usuario (numero, obligatorio)
    id_estado     NUMBER(10)   NOT NULL,                              -- columna id_estado (numero, obligatorio)
    id_direccion  NUMBER(10)   NOT NULL,                              -- columna id_direccion (numero, obligatorio)
    fecha_pedido  DATE         DEFAULT SYSDATE NOT NULL,              -- columna fecha_pedido (fecha, obligatorio, por defecto SYSDATE)
    monto_total   NUMBER(12,2) DEFAULT 0 NOT NULL,                    -- columna monto_total (numero, obligatorio, por defecto 0)
    CONSTRAINT pk_pedido           PRIMARY KEY (id_pedido),           -- llave primaria (id_pedido): identifica cada fila
    CONSTRAINT fk_pedido_usuario   FOREIGN KEY (id_usuario)   REFERENCES usuario (id_usuario),  -- llave foranea (id_usuario) hacia la tabla usuario
    CONSTRAINT fk_pedido_estado    FOREIGN KEY (id_estado)    REFERENCES estado_pedido (id_estado),  -- llave foranea (id_estado) hacia la tabla estado_pedido
    CONSTRAINT fk_pedido_direccion FOREIGN KEY (id_direccion) REFERENCES direccion_envio (id_direccion),  -- llave foranea (id_direccion) hacia la tabla direccion_envio
    CONSTRAINT ck_pedido_monto     CHECK (monto_total >= 0)           -- regla CHECK: (monto_total >= 0)
);                                                                    -- fin de la tabla

-- detalle_pedido: lineas de compra (producto, tamano, material, texto)
CREATE TABLE detalle_pedido (                                         -- crea la tabla detalle_pedido
    id_detalle           NUMBER(10)    NOT NULL,                      -- columna id_detalle (numero, obligatorio)
    id_pedido            NUMBER(10)    NOT NULL,                      -- columna id_pedido (numero, obligatorio)
    id_producto          NUMBER(10)    NOT NULL,                      -- columna id_producto (numero, obligatorio)
    id_tamano            NUMBER(10)    NOT NULL,                      -- columna id_tamano (numero, obligatorio)
    id_material          NUMBER(10)    NOT NULL,                      -- columna id_material (numero, obligatorio)
    cantidad             NUMBER(5)     NOT NULL,                      -- columna cantidad (numero, obligatorio)
    precio_unitario      NUMBER(10,2)  NOT NULL,                      -- columna precio_unitario (numero, obligatorio)
    texto_personalizado  VARCHAR2(500),                               -- columna texto_personalizado (texto)
    CONSTRAINT pk_detalle_pedido          PRIMARY KEY (id_detalle),   -- llave primaria (id_detalle): identifica cada fila
    CONSTRAINT fk_detalle_pedido_pedido   FOREIGN KEY (id_pedido)   REFERENCES pedido (id_pedido),  -- llave foranea (id_pedido) hacia la tabla pedido
    CONSTRAINT fk_detalle_pedido_producto FOREIGN KEY (id_producto) REFERENCES producto (id_producto),  -- llave foranea (id_producto) hacia la tabla producto
    CONSTRAINT fk_detalle_pedido_tamano   FOREIGN KEY (id_tamano)   REFERENCES tamano (id_tamano),  -- llave foranea (id_tamano) hacia la tabla tamano
    CONSTRAINT fk_detalle_pedido_material FOREIGN KEY (id_material) REFERENCES material (id_material),  -- llave foranea (id_material) hacia la tabla material
    CONSTRAINT ck_detalle_cantidad        CHECK (cantidad > 0),       -- regla CHECK: (cantidad > 0),
    CONSTRAINT ck_detalle_precio          CHECK (precio_unitario >= 0)  -- regla CHECK: (precio_unitario >= 0)
);                                                                    -- fin de la tabla

-- factura: comprobante emitido por pedido (una por pedido)
CREATE TABLE factura (                                                -- crea la tabla factura
    id_factura     NUMBER(10)   NOT NULL,                             -- columna id_factura (numero, obligatorio)
    id_pedido      NUMBER(10)   NOT NULL,                             -- columna id_pedido (numero, obligatorio)
    fecha_emision  DATE         DEFAULT SYSDATE NOT NULL,             -- columna fecha_emision (fecha, obligatorio, por defecto SYSDATE)
    subtotal       NUMBER(12,2) NOT NULL,                             -- columna subtotal (numero, obligatorio)
    impuesto       NUMBER(12,2) NOT NULL,                             -- columna impuesto (numero, obligatorio)
    monto_total    NUMBER(12,2) NOT NULL,                             -- columna monto_total (numero, obligatorio)
    CONSTRAINT pk_factura        PRIMARY KEY (id_factura),            -- llave primaria (id_factura): identifica cada fila
    CONSTRAINT fk_factura_pedido FOREIGN KEY (id_pedido) REFERENCES pedido (id_pedido),  -- llave foranea (id_pedido) hacia la tabla pedido
    CONSTRAINT uq_factura_pedido UNIQUE (id_pedido),                  -- valor unico (id_pedido): no se puede repetir
    CONSTRAINT ck_factura_montos CHECK (subtotal >= 0 AND impuesto >= 0 AND monto_total >= 0)  -- regla CHECK: (subtotal >= 0 AND impuesto >= 0 AND monto...
);                                                                    -- fin de la tabla

-- mensaje_contacto: mensajes del formulario publico (tabla independiente, sin cuenta de usuario)
CREATE TABLE mensaje_contacto (                                       -- crea la tabla mensaje_contacto
    id_mensaje          NUMBER(10)    NOT NULL,                       -- columna id_mensaje (numero, obligatorio)
    nombre_remitente    VARCHAR2(100) NOT NULL,                       -- columna nombre_remitente (texto, obligatorio)
    correo_remitente    VARCHAR2(150) NOT NULL,                       -- columna correo_remitente (texto, obligatorio)
    asunto              VARCHAR2(200) NOT NULL,                       -- columna asunto (texto, obligatorio)
    mensaje             VARCHAR2(2000) NOT NULL,                      -- columna mensaje (texto, obligatorio)
    fecha_envio         DATE          DEFAULT SYSDATE NOT NULL,       -- columna fecha_envio (fecha, obligatorio, por defecto SYSDATE)
    CONSTRAINT pk_mensaje_contacto PRIMARY KEY (id_mensaje)           -- llave primaria (id_mensaje): identifica cada fila
);                                                                    -- fin de la tabla


-- ====================================================================================================
-- PARTE 2. DATOS INICIALES
-- ====================================================================================================
-- Catalogos

-- Roles del sistema
INSERT INTO rol (id_rol, nombre_rol) VALUES (seq_rol.NEXTVAL, 'ADMIN');  -- inserta un registro en la tabla rol
INSERT INTO rol (id_rol, nombre_rol) VALUES (seq_rol.NEXTVAL, 'CLIENTE');  -- inserta un registro en la tabla rol

-- Estados del pedido (en el orden en que avanza una compra)
INSERT INTO estado_pedido (id_estado, nombre_estado) VALUES (seq_estado_pedido.NEXTVAL, 'Pendiente');  -- inserta un registro en la tabla estado_pedido
INSERT INTO estado_pedido (id_estado, nombre_estado) VALUES (seq_estado_pedido.NEXTVAL, 'Pagado');  -- inserta un registro en la tabla estado_pedido
INSERT INTO estado_pedido (id_estado, nombre_estado) VALUES (seq_estado_pedido.NEXTVAL, 'En preparacion');  -- inserta un registro en la tabla estado_pedido
INSERT INTO estado_pedido (id_estado, nombre_estado) VALUES (seq_estado_pedido.NEXTVAL, 'Enviado');  -- inserta un registro en la tabla estado_pedido
INSERT INTO estado_pedido (id_estado, nombre_estado) VALUES (seq_estado_pedido.NEXTVAL, 'Entregado');  -- inserta un registro en la tabla estado_pedido
INSERT INTO estado_pedido (id_estado, nombre_estado) VALUES (seq_estado_pedido.NEXTVAL, 'Cancelado');  -- inserta un registro en la tabla estado_pedido

-- Tamanos disponibles
INSERT INTO tamano (id_tamano, descripcion_tamano) VALUES (seq_tamano.NEXTVAL, 'Pequeno (15 cm)');  -- inserta un registro en la tabla tamano
INSERT INTO tamano (id_tamano, descripcion_tamano) VALUES (seq_tamano.NEXTVAL, 'Mediano (25 cm)');  -- inserta un registro en la tabla tamano
INSERT INTO tamano (id_tamano, descripcion_tamano) VALUES (seq_tamano.NEXTVAL, 'Grande (40 cm)');  -- inserta un registro en la tabla tamano

-- Materiales
INSERT INTO material (id_material, nombre_material) VALUES (seq_material.NEXTVAL, 'Madera');  -- inserta un registro en la tabla material
INSERT INTO material (id_material, nombre_material) VALUES (seq_material.NEXTVAL, 'Acrilico');  -- inserta un registro en la tabla material
INSERT INTO material (id_material, nombre_material) VALUES (seq_material.NEXTVAL, 'Cristal');  -- inserta un registro en la tabla material
INSERT INTO material (id_material, nombre_material) VALUES (seq_material.NEXTVAL, 'MDF');  -- inserta un registro en la tabla material

-- Categorias de productos
INSERT INTO categoria (id_categoria, nombre_categoria, descripcion)   -- inserta un registro en la tabla categoria
VALUES (seq_categoria.NEXTVAL, 'Hogar', 'Decoracion personalizada para el hogar');  -- valores que se guardan
INSERT INTO categoria (id_categoria, nombre_categoria, descripcion)   -- inserta un registro en la tabla categoria
VALUES (seq_categoria.NEXTVAL, 'Bodas', 'Detalles y recuerdos para bodas');  -- valores que se guardan
INSERT INTO categoria (id_categoria, nombre_categoria, descripcion)   -- inserta un registro en la tabla categoria
VALUES (seq_categoria.NEXTVAL, 'Regalos', 'Regalos personalizados para toda ocasion');  -- valores que se guardan

-- Productos de prueba (la categoria se busca por nombre)
INSERT INTO producto (id_producto, id_categoria, nombre_producto, descripcion, precio_base, imagen_url)  -- inserta un registro en la tabla producto
VALUES (seq_producto.NEXTVAL, (SELECT id_categoria FROM categoria WHERE nombre_categoria = 'Hogar'),  -- valores que se guardan
        'Cuadro grabado', 'Cuadro decorativo con grabado personalizado', 12000, NULL);  -- resto de los valores que se guardan
INSERT INTO producto (id_producto, id_categoria, nombre_producto, descripcion, precio_base, imagen_url)  -- inserta un registro en la tabla producto
VALUES (seq_producto.NEXTVAL, (SELECT id_categoria FROM categoria WHERE nombre_categoria = 'Regalos'),  -- valores que se guardan
        'Caja de recuerdos', 'Caja personalizada para guardar recuerdos', 9500, NULL);  -- resto de los valores que se guardan
INSERT INTO producto (id_producto, id_categoria, nombre_producto, descripcion, precio_base, imagen_url)  -- inserta un registro en la tabla producto
VALUES (seq_producto.NEXTVAL, (SELECT id_categoria FROM categoria WHERE nombre_categoria = 'Bodas'),  -- valores que se guardan
        'Letrero de bienvenida', 'Letrero para recibir a los invitados', 18000, NULL);  -- resto de los valores que se guardan
INSERT INTO producto (id_producto, id_categoria, nombre_producto, descripcion, precio_base, imagen_url)  -- inserta un registro en la tabla producto
VALUES (seq_producto.NEXTVAL, (SELECT id_categoria FROM categoria WHERE nombre_categoria = 'Regalos'),  -- valores que se guardan
        'Llavero personalizado', 'Llavero con nombre o frase', 3500, NULL);  -- resto de los valores que se guardan
INSERT INTO producto (id_producto, id_categoria, nombre_producto, descripcion, precio_base, imagen_url)  -- inserta un registro en la tabla producto
VALUES (seq_producto.NEXTVAL, (SELECT id_categoria FROM categoria WHERE nombre_categoria = 'Bodas'),  -- valores que se guardan
        'Copa grabada', 'Copa de cristal con grabado', 7500, NULL);   -- resto de los valores que se guardan
INSERT INTO producto (id_producto, id_categoria, nombre_producto, descripcion, precio_base, imagen_url)  -- inserta un registro en la tabla producto
VALUES (seq_producto.NEXTVAL, (SELECT id_categoria FROM categoria WHERE nombre_categoria = 'Hogar'),  -- valores que se guardan
        'Portarretratos', 'Portarretratos con texto personalizado', 8000, NULL);  -- resto de los valores que se guardan

-- Tamanos permitidos por producto (ajuste de precio: pequeno +0, mediano +2500, grande +5000)
-- Cuadro grabado: pequeno, mediano, grande
INSERT INTO producto_tamano (id_producto_tamano, id_producto, id_tamano, ajuste_precio)  -- inserta un registro en la tabla producto_tamano
VALUES (seq_producto_tamano.NEXTVAL, (SELECT id_producto FROM producto WHERE nombre_producto = 'Cuadro grabado'),  -- valores que se guardan
        (SELECT id_tamano FROM tamano WHERE descripcion_tamano LIKE 'Pequeno%'), 0);  -- resto de los valores (uno sale de una subconsulta que busca su id)
INSERT INTO producto_tamano (id_producto_tamano, id_producto, id_tamano, ajuste_precio)  -- inserta un registro en la tabla producto_tamano
VALUES (seq_producto_tamano.NEXTVAL, (SELECT id_producto FROM producto WHERE nombre_producto = 'Cuadro grabado'),  -- valores que se guardan
        (SELECT id_tamano FROM tamano WHERE descripcion_tamano LIKE 'Mediano%'), 2500);  -- resto de los valores (uno sale de una subconsulta que busca su id)
INSERT INTO producto_tamano (id_producto_tamano, id_producto, id_tamano, ajuste_precio)  -- inserta un registro en la tabla producto_tamano
VALUES (seq_producto_tamano.NEXTVAL, (SELECT id_producto FROM producto WHERE nombre_producto = 'Cuadro grabado'),  -- valores que se guardan
        (SELECT id_tamano FROM tamano WHERE descripcion_tamano LIKE 'Grande%'), 5000);  -- resto de los valores (uno sale de una subconsulta que busca su id)
-- Caja de recuerdos: pequeno, mediano
INSERT INTO producto_tamano (id_producto_tamano, id_producto, id_tamano, ajuste_precio)  -- inserta un registro en la tabla producto_tamano
VALUES (seq_producto_tamano.NEXTVAL, (SELECT id_producto FROM producto WHERE nombre_producto = 'Caja de recuerdos'),  -- valores que se guardan
        (SELECT id_tamano FROM tamano WHERE descripcion_tamano LIKE 'Pequeno%'), 0);  -- resto de los valores (uno sale de una subconsulta que busca su id)
INSERT INTO producto_tamano (id_producto_tamano, id_producto, id_tamano, ajuste_precio)  -- inserta un registro en la tabla producto_tamano
VALUES (seq_producto_tamano.NEXTVAL, (SELECT id_producto FROM producto WHERE nombre_producto = 'Caja de recuerdos'),  -- valores que se guardan
        (SELECT id_tamano FROM tamano WHERE descripcion_tamano LIKE 'Mediano%'), 2500);  -- resto de los valores (uno sale de una subconsulta que busca su id)
-- Letrero de bienvenida: mediano, grande
INSERT INTO producto_tamano (id_producto_tamano, id_producto, id_tamano, ajuste_precio)  -- inserta un registro en la tabla producto_tamano
VALUES (seq_producto_tamano.NEXTVAL, (SELECT id_producto FROM producto WHERE nombre_producto = 'Letrero de bienvenida'),  -- valores que se guardan
        (SELECT id_tamano FROM tamano WHERE descripcion_tamano LIKE 'Mediano%'), 0);  -- resto de los valores (uno sale de una subconsulta que busca su id)
INSERT INTO producto_tamano (id_producto_tamano, id_producto, id_tamano, ajuste_precio)  -- inserta un registro en la tabla producto_tamano
VALUES (seq_producto_tamano.NEXTVAL, (SELECT id_producto FROM producto WHERE nombre_producto = 'Letrero de bienvenida'),  -- valores que se guardan
        (SELECT id_tamano FROM tamano WHERE descripcion_tamano LIKE 'Grande%'), 5000);  -- resto de los valores (uno sale de una subconsulta que busca su id)
-- Llavero personalizado: solo pequeno
INSERT INTO producto_tamano (id_producto_tamano, id_producto, id_tamano, ajuste_precio)  -- inserta un registro en la tabla producto_tamano
VALUES (seq_producto_tamano.NEXTVAL, (SELECT id_producto FROM producto WHERE nombre_producto = 'Llavero personalizado'),  -- valores que se guardan
        (SELECT id_tamano FROM tamano WHERE descripcion_tamano LIKE 'Pequeno%'), 0);  -- resto de los valores (uno sale de una subconsulta que busca su id)
-- Copa grabada: pequeno, mediano
INSERT INTO producto_tamano (id_producto_tamano, id_producto, id_tamano, ajuste_precio)  -- inserta un registro en la tabla producto_tamano
VALUES (seq_producto_tamano.NEXTVAL, (SELECT id_producto FROM producto WHERE nombre_producto = 'Copa grabada'),  -- valores que se guardan
        (SELECT id_tamano FROM tamano WHERE descripcion_tamano LIKE 'Pequeno%'), 0);  -- resto de los valores (uno sale de una subconsulta que busca su id)
INSERT INTO producto_tamano (id_producto_tamano, id_producto, id_tamano, ajuste_precio)  -- inserta un registro en la tabla producto_tamano
VALUES (seq_producto_tamano.NEXTVAL, (SELECT id_producto FROM producto WHERE nombre_producto = 'Copa grabada'),  -- valores que se guardan
        (SELECT id_tamano FROM tamano WHERE descripcion_tamano LIKE 'Mediano%'), 2500);  -- resto de los valores (uno sale de una subconsulta que busca su id)
-- Portarretratos: pequeno, mediano, grande
INSERT INTO producto_tamano (id_producto_tamano, id_producto, id_tamano, ajuste_precio)  -- inserta un registro en la tabla producto_tamano
VALUES (seq_producto_tamano.NEXTVAL, (SELECT id_producto FROM producto WHERE nombre_producto = 'Portarretratos'),  -- valores que se guardan
        (SELECT id_tamano FROM tamano WHERE descripcion_tamano LIKE 'Pequeno%'), 0);  -- resto de los valores (uno sale de una subconsulta que busca su id)
INSERT INTO producto_tamano (id_producto_tamano, id_producto, id_tamano, ajuste_precio)  -- inserta un registro en la tabla producto_tamano
VALUES (seq_producto_tamano.NEXTVAL, (SELECT id_producto FROM producto WHERE nombre_producto = 'Portarretratos'),  -- valores que se guardan
        (SELECT id_tamano FROM tamano WHERE descripcion_tamano LIKE 'Mediano%'), 2500);  -- resto de los valores (uno sale de una subconsulta que busca su id)
INSERT INTO producto_tamano (id_producto_tamano, id_producto, id_tamano, ajuste_precio)  -- inserta un registro en la tabla producto_tamano
VALUES (seq_producto_tamano.NEXTVAL, (SELECT id_producto FROM producto WHERE nombre_producto = 'Portarretratos'),  -- valores que se guardan
        (SELECT id_tamano FROM tamano WHERE descripcion_tamano LIKE 'Grande%'), 5000);  -- resto de los valores (uno sale de una subconsulta que busca su id)

-- Materiales permitidos por producto
INSERT INTO producto_material (id_producto, id_material)              -- inserta un registro en la tabla producto_material
VALUES ((SELECT id_producto FROM producto WHERE nombre_producto = 'Cuadro grabado'),  -- valores que se guardan
        (SELECT id_material FROM material WHERE nombre_material = 'Madera'));  -- resto de los valores (uno sale de una subconsulta que busca su id)
INSERT INTO producto_material (id_producto, id_material)              -- inserta un registro en la tabla producto_material
VALUES ((SELECT id_producto FROM producto WHERE nombre_producto = 'Cuadro grabado'),  -- valores que se guardan
        (SELECT id_material FROM material WHERE nombre_material = 'MDF'));  -- resto de los valores (uno sale de una subconsulta que busca su id)
INSERT INTO producto_material (id_producto, id_material)              -- inserta un registro en la tabla producto_material
VALUES ((SELECT id_producto FROM producto WHERE nombre_producto = 'Caja de recuerdos'),  -- valores que se guardan
        (SELECT id_material FROM material WHERE nombre_material = 'Madera'));  -- resto de los valores (uno sale de una subconsulta que busca su id)
INSERT INTO producto_material (id_producto, id_material)              -- inserta un registro en la tabla producto_material
VALUES ((SELECT id_producto FROM producto WHERE nombre_producto = 'Caja de recuerdos'),  -- valores que se guardan
        (SELECT id_material FROM material WHERE nombre_material = 'MDF'));  -- resto de los valores (uno sale de una subconsulta que busca su id)
INSERT INTO producto_material (id_producto, id_material)              -- inserta un registro en la tabla producto_material
VALUES ((SELECT id_producto FROM producto WHERE nombre_producto = 'Letrero de bienvenida'),  -- valores que se guardan
        (SELECT id_material FROM material WHERE nombre_material = 'Madera'));  -- resto de los valores (uno sale de una subconsulta que busca su id)
INSERT INTO producto_material (id_producto, id_material)              -- inserta un registro en la tabla producto_material
VALUES ((SELECT id_producto FROM producto WHERE nombre_producto = 'Letrero de bienvenida'),  -- valores que se guardan
        (SELECT id_material FROM material WHERE nombre_material = 'Acrilico'));  -- resto de los valores (uno sale de una subconsulta que busca su id)
INSERT INTO producto_material (id_producto, id_material)              -- inserta un registro en la tabla producto_material
VALUES ((SELECT id_producto FROM producto WHERE nombre_producto = 'Llavero personalizado'),  -- valores que se guardan
        (SELECT id_material FROM material WHERE nombre_material = 'Acrilico'));  -- resto de los valores (uno sale de una subconsulta que busca su id)
INSERT INTO producto_material (id_producto, id_material)              -- inserta un registro en la tabla producto_material
VALUES ((SELECT id_producto FROM producto WHERE nombre_producto = 'Copa grabada'),  -- valores que se guardan
        (SELECT id_material FROM material WHERE nombre_material = 'Cristal'));  -- resto de los valores (uno sale de una subconsulta que busca su id)
INSERT INTO producto_material (id_producto, id_material)              -- inserta un registro en la tabla producto_material
VALUES ((SELECT id_producto FROM producto WHERE nombre_producto = 'Portarretratos'),  -- valores que se guardan
        (SELECT id_material FROM material WHERE nombre_material = 'Madera'));  -- resto de los valores (uno sale de una subconsulta que busca su id)
INSERT INTO producto_material (id_producto, id_material)              -- inserta un registro en la tabla producto_material
VALUES ((SELECT id_producto FROM producto WHERE nombre_producto = 'Portarretratos'),  -- valores que se guardan
        (SELECT id_material FROM material WHERE nombre_material = 'Acrilico'));  -- resto de los valores (uno sale de una subconsulta que busca su id)

-- Usuarios de prueba (contrasena ficticia, no es un hash real)
INSERT INTO usuario (id_usuario, nombre, correo, contrasena)          -- inserta un registro en la tabla usuario
VALUES (seq_usuario.NEXTVAL, 'Administrador del Sistema', 'admin@ejemplo.com', 'clave_demo_admin');  -- valores que se guardan
INSERT INTO usuario (id_usuario, nombre, correo, contrasena)          -- inserta un registro en la tabla usuario
VALUES (seq_usuario.NEXTVAL, 'Maria Rodriguez', 'cliente1@ejemplo.com', 'clave_demo_1');  -- valores que se guardan
INSERT INTO usuario (id_usuario, nombre, correo, contrasena)          -- inserta un registro en la tabla usuario
VALUES (seq_usuario.NEXTVAL, 'Carlos Jimenez', 'cliente2@ejemplo.com', 'clave_demo_2');  -- valores que se guardan

-- Asignacion de roles
INSERT INTO usuario_rol (id_usuario, id_rol)                          -- inserta un registro en la tabla usuario_rol
VALUES ((SELECT id_usuario FROM usuario WHERE correo = 'admin@ejemplo.com'),  -- valores que se guardan
        (SELECT id_rol FROM rol WHERE nombre_rol = 'ADMIN'));         -- resto de los valores (uno sale de una subconsulta que busca su id)
INSERT INTO usuario_rol (id_usuario, id_rol)                          -- inserta un registro en la tabla usuario_rol
VALUES ((SELECT id_usuario FROM usuario WHERE correo = 'cliente1@ejemplo.com'),  -- valores que se guardan
        (SELECT id_rol FROM rol WHERE nombre_rol = 'CLIENTE'));       -- resto de los valores (uno sale de una subconsulta que busca su id)
INSERT INTO usuario_rol (id_usuario, id_rol)                          -- inserta un registro en la tabla usuario_rol
VALUES ((SELECT id_usuario FROM usuario WHERE correo = 'cliente2@ejemplo.com'),  -- valores que se guardan
        (SELECT id_rol FROM rol WHERE nombre_rol = 'CLIENTE'));       -- resto de los valores (uno sale de una subconsulta que busca su id)

-- Direcciones de envio de prueba (cliente1 tiene dos)
INSERT INTO direccion_envio (id_direccion, id_usuario, provincia, canton, distrito, senas_exactas, codigo_postal)  -- inserta un registro en la tabla direccion_envio
VALUES (seq_direccion_envio.NEXTVAL, (SELECT id_usuario FROM usuario WHERE correo = 'cliente1@ejemplo.com'),  -- valores que se guardan
        'Heredia', 'Santo Domingo', 'Santo Tomas', 'Casa blanca, 200 m norte de la iglesia', '40302');  -- resto de los valores que se guardan
INSERT INTO direccion_envio (id_direccion, id_usuario, provincia, canton, distrito, senas_exactas, codigo_postal)  -- inserta un registro en la tabla direccion_envio
VALUES (seq_direccion_envio.NEXTVAL, (SELECT id_usuario FROM usuario WHERE correo = 'cliente1@ejemplo.com'),  -- valores que se guardan
        'San Jose', 'Escazu', 'San Rafael', 'Oficina 5, edificio azul', '10203');  -- resto de los valores que se guardan
INSERT INTO direccion_envio (id_direccion, id_usuario, provincia, canton, distrito, senas_exactas, codigo_postal)  -- inserta un registro en la tabla direccion_envio
VALUES (seq_direccion_envio.NEXTVAL, (SELECT id_usuario FROM usuario WHERE correo = 'cliente2@ejemplo.com'),  -- valores que se guardan
        'Alajuela', 'Alajuela', 'San Jose', 'Casa 12, residencial Los Pinos', '20101');  -- resto de los valores que se guardan

COMMIT;                                                               -- guarda los cambios


-- ====================================================================================================
-- PARTE 3. VISTAS
-- ====================================================================================================
-- Modulo usuarios y envio

-- Usuarios con su rol (sin contrasena).
CREATE OR REPLACE VIEW v_usuarios_roles AS                            -- crea la vista v_usuarios_roles
SELECT u.id_usuario, u.nombre, u.correo, u.fecha_registro, r.nombre_rol  -- consulta columnas: id_usuario, nombre, correo, fecha_registro, nombr...
FROM usuario u                                                        -- de la tabla usuario (alias u)
INNER JOIN usuario_rol ur ON ur.id_usuario = u.id_usuario             -- une con la tabla usuario_rol para traer sus datos
INNER JOIN rol r          ON r.id_rol      = ur.id_rol;               -- une con la tabla rol para traer sus datos

-- Direcciones de envio con el nombre de su dueno.
CREATE OR REPLACE VIEW v_direcciones_usuario AS                       -- crea la vista v_direcciones_usuario
SELECT d.id_direccion, d.id_usuario, u.nombre AS nombre_usuario,      -- consulta columnas: id_direccion, id_usuario, nombre_usuario
       d.provincia, d.canton, d.distrito, d.senas_exactas, d.codigo_postal  -- columnas: provincia, canton, distrito, senas_exactas, codig...
FROM direccion_envio d                                                -- de la tabla direccion_envio (alias d)
INNER JOIN usuario u ON u.id_usuario = d.id_usuario;                  -- une con la tabla usuario para traer sus datos

-- Facturas con el cliente y el estado del pedido.
CREATE OR REPLACE VIEW v_facturas_detalle AS                          -- crea la vista v_facturas_detalle
SELECT f.id_factura, f.fecha_emision, f.subtotal, f.impuesto, f.monto_total,  -- consulta columnas: id_factura, fecha_emision, subtotal, impuesto, mo...
       p.id_pedido, u.nombre AS cliente, e.nombre_estado AS estado_pedido  -- columnas: id_pedido, cliente, estado_pedido
FROM factura f                                                        -- de la tabla factura (alias f)
INNER JOIN pedido p        ON p.id_pedido  = f.id_pedido              -- une con la tabla pedido para traer sus datos
INNER JOIN usuario u       ON u.id_usuario = p.id_usuario             -- une con la tabla usuario para traer sus datos
INNER JOIN estado_pedido e ON e.id_estado  = p.id_estado;             -- une con la tabla estado_pedido para traer sus datos

-- Mensajes de contacto, los mas recientes primero.
CREATE OR REPLACE VIEW v_mensajes_contacto AS                         -- crea la vista v_mensajes_contacto
SELECT id_mensaje, nombre_remitente, correo_remitente, asunto, mensaje, fecha_envio  -- consulta columnas: id_mensaje, nombre_remitente, correo_remitente, a...
FROM mensaje_contacto                                                 -- de la tabla mensaje_contacto
ORDER BY fecha_envio DESC;                                            -- ordena por fecha_envio DESC

-- Modulo catalogo

-- Productos con el nombre de su categoria.
CREATE OR REPLACE VIEW v_productos_general AS                         -- crea la vista v_productos_general
SELECT p.id_producto,                                                 -- consulta columnas: id_producto
       p.nombre_producto,                                             -- columnas: nombre_producto
       p.descripcion,                                                 -- columnas: descripcion
       p.precio_base,                                                 -- columnas: precio_base
       p.imagen_url,                                                  -- columnas: imagen_url
       c.id_categoria,                                                -- columnas: id_categoria
       c.nombre_categoria                                             -- columnas: nombre_categoria
  FROM producto  p                                                    -- de la tabla producto (alias p)
  JOIN categoria c ON c.id_categoria = p.id_categoria;                -- une con la tabla categoria para traer sus datos

-- Variantes de cada producto (tamano y material) con su precio final.
CREATE OR REPLACE VIEW v_variantes_producto AS                        -- crea la vista v_variantes_producto
SELECT p.id_producto,                                                 -- consulta columnas: id_producto
       p.nombre_producto,                                             -- columnas: nombre_producto
       c.nombre_categoria,                                            -- columnas: nombre_categoria
       t.id_tamano,                                                   -- columnas: id_tamano
       t.descripcion_tamano,                                          -- columnas: descripcion_tamano
       m.id_material,                                                 -- columnas: id_material
       m.nombre_material,                                             -- columnas: nombre_material
       p.precio_base,                                                 -- columnas: precio_base
       NVL(pt.ajuste_precio, 0)                AS ajuste_precio,      -- columna calculada (ajuste_precio)
       p.precio_base + NVL(pt.ajuste_precio, 0) AS precio_final       -- columna calculada (precio_final)
  FROM producto          p                                            -- de la tabla producto (alias p)
  JOIN categoria         c  ON c.id_categoria = p.id_categoria        -- une con la tabla categoria para traer sus datos
  JOIN producto_tamano   pt ON pt.id_producto = p.id_producto         -- une con la tabla producto_tamano para traer sus datos
  JOIN tamano            t  ON t.id_tamano    = pt.id_tamano          -- une con la tabla tamano para traer sus datos
  JOIN producto_material pm ON pm.id_producto = p.id_producto         -- une con la tabla producto_material para traer sus datos
  JOIN material          m  ON m.id_material  = pm.id_material;       -- une con la tabla material para traer sus datos

-- Modulo compra

-- Pedidos con cliente, estado, zona de envio y cantidad de lineas.
CREATE OR REPLACE VIEW v_pedidos_resumen AS                           -- crea la vista v_pedidos_resumen
SELECT pe.id_pedido,                                                  -- consulta columnas: id_pedido
       pe.id_usuario,                                                 -- columnas: id_usuario
       u.nombre          AS nombre_usuario,                           -- columnas: nombre_usuario
       u.correo,                                                      -- columnas: correo
       pe.id_estado,                                                  -- columnas: id_estado
       es.nombre_estado,                                              -- columnas: nombre_estado
       pe.id_direccion,                                               -- columnas: id_direccion
       d.provincia,                                                   -- columnas: provincia
       d.canton,                                                      -- columnas: canton
       d.distrito,                                                    -- columnas: distrito
       pe.fecha_pedido,                                               -- columnas: fecha_pedido
       pe.monto_total,                                                -- columnas: monto_total
       (SELECT COUNT(*) FROM detalle_pedido dp WHERE dp.id_pedido = pe.id_pedido) AS cantidad_lineas  -- cuenta los registros (cantidad_lineas)
  FROM pedido          pe                                             -- de la tabla pedido (alias pe)
  JOIN usuario         u  ON u.id_usuario    = pe.id_usuario          -- une con la tabla usuario para traer sus datos
  JOIN estado_pedido   es ON es.id_estado    = pe.id_estado           -- une con la tabla estado_pedido para traer sus datos
  JOIN direccion_envio d  ON d.id_direccion  = pe.id_direccion;       -- une con la tabla direccion_envio para traer sus datos

-- Lineas de pedido con producto, tamano, material y subtotal.
CREATE OR REPLACE VIEW v_detalle_pedido_completo AS                   -- crea la vista v_detalle_pedido_completo
SELECT dp.id_detalle,                                                 -- consulta columnas: id_detalle
       dp.id_pedido,                                                  -- columnas: id_pedido
       dp.id_producto,                                                -- columnas: id_producto
       p.nombre_producto,                                             -- columnas: nombre_producto
       dp.id_tamano,                                                  -- columnas: id_tamano
       t.descripcion_tamano,                                          -- columnas: descripcion_tamano
       dp.id_material,                                                -- columnas: id_material
       m.nombre_material,                                             -- columnas: nombre_material
       dp.cantidad,                                                   -- columnas: cantidad
       dp.precio_unitario,                                            -- columnas: precio_unitario
       dp.cantidad * dp.precio_unitario AS subtotal_linea,            -- columnas: subtotal_linea
       dp.texto_personalizado                                         -- columnas: texto_personalizado
  FROM detalle_pedido dp                                              -- de la tabla detalle_pedido (alias dp)
  JOIN producto       p ON p.id_producto = dp.id_producto             -- une con la tabla producto para traer sus datos
  JOIN tamano         t ON t.id_tamano   = dp.id_tamano               -- une con la tabla tamano para traer sus datos
  JOIN material       m ON m.id_material = dp.id_material;            -- une con la tabla material para traer sus datos


-- ====================================================================================================
-- PARTE 4. PAQUETES (funciones, CRUD por tabla y reportes con cursor)
-- ====================================================================================================

-- ----------------------------------------------------------------------------------------------------
-- PAQUETE PKG_FUNCIONES_USUARIOS: Funciones del modulo usuarios y envio
-- ----------------------------------------------------------------------------------------------------
CREATE OR REPLACE PACKAGE pkg_funciones_usuarios AS  -- especificacion del paquete pkg_funciones_usuarios: lo que se puede llamar desde afuera

    -- Indica si un correo ya esta registrado (1 = existe, 0 = no).
    FUNCTION fn_usuario_existe_correo (                                   -- declara la funcion fn_usuario_existe_correo
        p_correo IN usuario.correo%TYPE                                   -- parametro de entrada: correo
    ) RETURN NUMBER;                                                      -- fin de los parametros; devuelve NUMBER

    -- Devuelve el nombre de un usuario; pout_error = TRUE si no existe ('N/A').
    FUNCTION fn_usuario_nombre (                                          -- declara la funcion fn_usuario_nombre
        p_id_usuario IN  usuario.id_usuario%TYPE,                         -- parametro de entrada: id usuario
        pout_error   OUT BOOLEAN                                          -- parametro de salida: error
    ) RETURN VARCHAR2;                                                    -- fin de los parametros; devuelve VARCHAR2

    -- Indica si un usuario tiene un rol (1 = si, 0 = no).
    FUNCTION fn_usuario_tiene_rol (                                       -- declara la funcion fn_usuario_tiene_rol
        p_id_usuario IN usuario.id_usuario%TYPE,                          -- parametro de entrada: id usuario
        p_nombre_rol IN rol.nombre_rol%TYPE                               -- parametro de entrada: nombre rol
    ) RETURN NUMBER;                                                      -- fin de los parametros; devuelve NUMBER

    -- Cantidad de direcciones de envio de un usuario.
    FUNCTION fn_direccion_cantidad (                                      -- declara la funcion fn_direccion_cantidad
        p_id_usuario IN direccion_envio.id_usuario%TYPE                   -- parametro de entrada: id usuario
    ) RETURN NUMBER;                                                      -- fin de los parametros; devuelve NUMBER

    -- Arma la direccion en un solo texto; pout_error = TRUE si no existe ('N/A').
    FUNCTION fn_direccion_completa (                                      -- declara la funcion fn_direccion_completa
        p_id_direccion IN  direccion_envio.id_direccion%TYPE,             -- parametro de entrada: id direccion
        pout_error     OUT BOOLEAN                                        -- parametro de salida: error
    ) RETURN VARCHAR2;                                                    -- fin de los parametros; devuelve VARCHAR2

    -- Calcula el IVA (13%) de un subtotal, redondeado a 2 decimales.
    FUNCTION fn_calcular_iva (                                            -- declara la funcion fn_calcular_iva
        p_subtotal IN NUMBER                                              -- parametro de entrada: subtotal
    ) RETURN NUMBER;                                                      -- fin de los parametros; devuelve NUMBER
END pkg_funciones_usuarios;  -- fin de la especificacion
/

CREATE OR REPLACE PACKAGE BODY pkg_funciones_usuarios AS  -- cuerpo del paquete pkg_funciones_usuarios: el codigo de cada procedimiento/funcion

    -- Indica si un correo ya esta registrado (1 = existe, 0 = no).
    FUNCTION fn_usuario_existe_correo (                                   -- funcion fn_usuario_existe_correo del paquete (recibe parametros)
        p_correo IN usuario.correo%TYPE                                   -- parametro de entrada: correo
    ) RETURN NUMBER IS                                                    -- fin de los parametros; devuelve NUMBER
        var_total NUMBER;              -- cantidad de usuarios con ese correo
    BEGIN                                                                 -- inicia la logica de la funcion
        -- Cuenta los usuarios con ese correo (sin importar mayusculas)
        SELECT COUNT(*) INTO var_total                                    -- cuenta los registros y guarda el resultado en var_total
        FROM usuario                                                      -- de la tabla usuario
        WHERE LOWER(correo) = LOWER(p_correo);                            -- solo las filas donde LOWER(correo) = LOWER(p_correo)

        IF var_total > 0 THEN                                             -- comprueba: var_total > 0
            RETURN 1;                                                     -- devuelve 1
        ELSE                                                              -- en cualquier otro caso
            RETURN 0;                                                     -- devuelve 0
        END IF;                                                           -- fin del IF
    END fn_usuario_existe_correo;                                         -- fin de la funcion

    -- Devuelve el nombre de un usuario; pout_error = TRUE si no existe ('N/A').
    FUNCTION fn_usuario_nombre (                                          -- funcion fn_usuario_nombre del paquete (recibe parametros)
        p_id_usuario IN  usuario.id_usuario%TYPE,                         -- parametro de entrada: id usuario
        pout_error   OUT BOOLEAN                                          -- parametro de salida: error
    ) RETURN VARCHAR2 IS                                                  -- fin de los parametros; devuelve VARCHAR2
        var_nombre usuario.nombre%TYPE;                                   -- variable local nombre (usuario.nombre%TYPE)
    BEGIN                                                                 -- inicia la logica de la funcion
        SELECT nombre INTO var_nombre                                     -- consulta columnas: nombre y guarda el resultado en var_nombre
        FROM usuario                                                      -- de la tabla usuario
        WHERE id_usuario = p_id_usuario;                                  -- solo las filas donde id_usuario = p_id_usuario

        pout_error := FALSE;                                              -- guarda en pout_error: FALSE
        RETURN var_nombre;                                                -- devuelve var_nombre
    EXCEPTION                                                             -- si algo falla, el control pasa a este manejador de errores
        WHEN NO_DATA_FOUND THEN                                           -- si ocurre: el registro buscado no existe
            pout_error := TRUE;                                           -- guarda en pout_error: TRUE
            var_nombre := 'N/A';                                          -- guarda en var_nombre: 'N/A'
            RETURN var_nombre;                                            -- devuelve var_nombre
    END fn_usuario_nombre;                                                -- fin de la funcion

    -- Indica si un usuario tiene un rol (1 = si, 0 = no).
    FUNCTION fn_usuario_tiene_rol (                                       -- funcion fn_usuario_tiene_rol del paquete (recibe parametros)
        p_id_usuario IN usuario.id_usuario%TYPE,                          -- parametro de entrada: id usuario
        p_nombre_rol IN rol.nombre_rol%TYPE                               -- parametro de entrada: nombre rol
    ) RETURN NUMBER IS                                                    -- fin de los parametros; devuelve NUMBER
        var_total NUMBER;                                                 -- variable local total (NUMBER)
    BEGIN                                                                 -- inicia la logica de la funcion
        -- Une usuario_rol con rol para buscar el nombre del rol
        SELECT COUNT(*) INTO var_total                                    -- cuenta los registros y guarda el resultado en var_total
        FROM usuario_rol ur                                               -- de la tabla usuario_rol (alias ur)
        INNER JOIN rol r ON r.id_rol = ur.id_rol                          -- une con la tabla rol para traer sus datos
        WHERE ur.id_usuario = p_id_usuario                                -- solo las filas donde ur.id_usuario = p_id_usuario
          AND r.nombre_rol  = p_nombre_rol;                               -- ademas: r.nombre_rol = p_nombre_rol

        IF var_total > 0 THEN                                             -- comprueba: var_total > 0
            RETURN 1;                                                     -- devuelve 1
        ELSE                                                              -- en cualquier otro caso
            RETURN 0;                                                     -- devuelve 0
        END IF;                                                           -- fin del IF
    END fn_usuario_tiene_rol;                                             -- fin de la funcion

    -- Cantidad de direcciones de envio de un usuario.
    FUNCTION fn_direccion_cantidad (                                      -- funcion fn_direccion_cantidad del paquete (recibe parametros)
        p_id_usuario IN direccion_envio.id_usuario%TYPE                   -- parametro de entrada: id usuario
    ) RETURN NUMBER IS                                                    -- fin de los parametros; devuelve NUMBER
        var_total NUMBER;                                                 -- variable local total (NUMBER)
    BEGIN                                                                 -- inicia la logica de la funcion
        SELECT COUNT(*) INTO var_total                                    -- cuenta los registros y guarda el resultado en var_total
        FROM direccion_envio                                              -- de la tabla direccion_envio
        WHERE id_usuario = p_id_usuario;                                  -- solo las filas donde id_usuario = p_id_usuario

        RETURN var_total;                                                 -- devuelve var_total
    END fn_direccion_cantidad;                                            -- fin de la funcion

    -- Arma la direccion en un solo texto; pout_error = TRUE si no existe ('N/A').
    FUNCTION fn_direccion_completa (                                      -- funcion fn_direccion_completa del paquete (recibe parametros)
        p_id_direccion IN  direccion_envio.id_direccion%TYPE,             -- parametro de entrada: id direccion
        pout_error     OUT BOOLEAN                                        -- parametro de salida: error
    ) RETURN VARCHAR2 IS                                                  -- fin de los parametros; devuelve VARCHAR2
        var_texto VARCHAR2(500);                                          -- variable local texto (VARCHAR2(500))
    BEGIN                                                                 -- inicia la logica de la funcion
        -- Concatena (||) las columnas de la direccion
        SELECT provincia || ', ' || canton || ', ' || distrito || '. ' || senas_exactas  -- consulta columnas: provincia || ', ' || canton || ', ' || senas_exactas
        INTO var_texto                                                    -- guarda el resultado en var_texto
        FROM direccion_envio                                              -- de la tabla direccion_envio
        WHERE id_direccion = p_id_direccion;                              -- solo las filas donde id_direccion = p_id_direccion

        pout_error := FALSE;                                              -- guarda en pout_error: FALSE
        RETURN var_texto;                                                 -- devuelve var_texto
    EXCEPTION                                                             -- si algo falla, el control pasa a este manejador de errores
        WHEN NO_DATA_FOUND THEN                                           -- si ocurre: el registro buscado no existe
            pout_error := TRUE;                                           -- guarda en pout_error: TRUE
            var_texto := 'N/A';                                           -- guarda en var_texto: 'N/A'
            RETURN var_texto;                                             -- devuelve var_texto
    END fn_direccion_completa;                                            -- fin de la funcion

    -- Calcula el IVA (13%) de un subtotal, redondeado a 2 decimales.
    FUNCTION fn_calcular_iva (                                            -- funcion fn_calcular_iva del paquete (recibe parametros)
        p_subtotal IN NUMBER                                              -- parametro de entrada: subtotal
    ) RETURN NUMBER IS                                                    -- fin de los parametros; devuelve NUMBER
    BEGIN                                                                 -- inicia la logica de la funcion
        RETURN ROUND(p_subtotal * 0.13, 2);                               -- devuelve ROUND(p_subtotal * 0.13, 2)
    END fn_calcular_iva;                                                  -- fin de la funcion
END pkg_funciones_usuarios;  -- fin del cuerpo del paquete
/

-- ----------------------------------------------------------------------------------------------------
-- PAQUETE PKG_FUNCIONES_CATALOGO: Funciones del modulo catalogo
-- ----------------------------------------------------------------------------------------------------
CREATE OR REPLACE PACKAGE pkg_funciones_catalogo AS  -- especificacion del paquete pkg_funciones_catalogo: lo que se puede llamar desde afuera

    -- Precio final del producto: precio_base + ajuste_precio del tamano.
    FUNCTION fn_precio_final (                                            -- declara la funcion fn_precio_final
        p_id_producto IN NUMBER,                                          -- parametro de entrada: id producto
        p_id_tamano   IN NUMBER                                           -- parametro de entrada: id tamano
    ) RETURN NUMBER;                                                      -- fin de los parametros; devuelve NUMBER

    -- Valida la combinacion producto-tamano-material (1 = valida, 0 = no existe).
    FUNCTION fn_existe_variante (                                         -- declara la funcion fn_existe_variante
        p_id_producto IN NUMBER,                                          -- parametro de entrada: id producto
        p_id_tamano   IN NUMBER,                                          -- parametro de entrada: id tamano
        p_id_material IN NUMBER                                           -- parametro de entrada: id material
    ) RETURN NUMBER;                                                      -- fin de los parametros; devuelve NUMBER

    -- Cantidad de productos de una categoria.
    FUNCTION fn_contar_productos_categoria (                              -- declara la funcion fn_contar_productos_categoria
        p_id_categoria IN NUMBER                                          -- parametro de entrada: id categoria
    ) RETURN NUMBER;                                                      -- fin de los parametros; devuelve NUMBER
END pkg_funciones_catalogo;  -- fin de la especificacion
/

CREATE OR REPLACE PACKAGE BODY pkg_funciones_catalogo AS  -- cuerpo del paquete pkg_funciones_catalogo: el codigo de cada procedimiento/funcion

    -- Precio final del producto: precio_base + ajuste_precio del tamano.
    FUNCTION fn_precio_final (                                            -- funcion fn_precio_final del paquete (recibe parametros)
        p_id_producto IN NUMBER,                                          -- parametro de entrada: id producto
        p_id_tamano   IN NUMBER                                           -- parametro de entrada: id tamano
    ) RETURN NUMBER                                                       -- fin de los parametros; devuelve NUMBER
    AS                                                                    -- empieza la zona de declaraciones
        v_precio NUMBER(12,2);                                            -- variable local precio (NUMBER(12,2))
    BEGIN                                                                 -- inicia la logica de la funcion
        SELECT p.precio_base + NVL(pt.ajuste_precio, 0)                   -- consulta columna calculada (p.precio_base + NVL(pt.ajus...)
          INTO v_precio                                                   -- guarda el resultado en v_precio
          FROM producto p                                                 -- de la tabla producto (alias p)
          JOIN producto_tamano pt ON pt.id_producto = p.id_producto       -- une con la tabla producto_tamano para traer sus datos
         WHERE p.id_producto = p_id_producto                              -- solo las filas donde p.id_producto = p_id_producto
           AND pt.id_tamano  = p_id_tamano                                -- ademas: pt.id_tamano = p_id_tamano
           AND ROWNUM = 1;                                                -- ademas: ROWNUM = 1
        RETURN v_precio;                                                  -- devuelve v_precio
    EXCEPTION                                                             -- si algo falla, el control pasa a este manejador de errores
        -- NO_DATA_FOUND: el producto no existe o no tiene ese tamano asignado.
        WHEN NO_DATA_FOUND THEN                                           -- si ocurre: el registro buscado no existe
            RETURN NULL;                                                  -- devuelve NULL
        WHEN OTHERS THEN                                                  -- si ocurre: cualquier otro error inesperado
            RAISE_APPLICATION_ERROR(-20999, 'fn_precio_final: ' || SQLERRM);  -- informa el error -20999: error inesperado
    END fn_precio_final;                                                  -- fin de la funcion

    -- Valida la combinacion producto-tamano-material (1 = valida, 0 = no existe).
    FUNCTION fn_existe_variante (                                         -- funcion fn_existe_variante del paquete (recibe parametros)
        p_id_producto IN NUMBER,                                          -- parametro de entrada: id producto
        p_id_tamano   IN NUMBER,                                          -- parametro de entrada: id tamano
        p_id_material IN NUMBER                                           -- parametro de entrada: id material
    ) RETURN NUMBER                                                       -- fin de los parametros; devuelve NUMBER
    AS                                                                    -- empieza la zona de declaraciones
        v_existe NUMBER := 0;                                             -- variable local existe (NUMBER) (empieza en 0)
    BEGIN                                                                 -- inicia la logica de la funcion
        SELECT COUNT(*)                                                   -- cuenta los registros
          INTO v_existe                                                   -- guarda el resultado en v_existe
          FROM dual                                                       -- tabla DUAL de Oracle (una fila de apoyo)
         WHERE EXISTS (SELECT 1 FROM producto_tamano pt                   -- solo las filas donde EXISTS (SELECT 1 FROM producto_tamano pt
                        WHERE pt.id_producto = p_id_producto              -- solo las filas donde pt.id_producto = p_id_producto
                          AND pt.id_tamano   = p_id_tamano)               -- ademas: pt.id_tamano = p_id_tamano)
           AND EXISTS (SELECT 1 FROM producto_material pm                 -- ademas: EXISTS (SELECT 1 FROM producto_material pm
                        WHERE pm.id_producto = p_id_producto              -- solo las filas donde pm.id_producto = p_id_producto
                          AND pm.id_material = p_id_material);            -- ademas: pm.id_material = p_id_material)
        RETURN CASE WHEN v_existe > 0 THEN 1 ELSE 0 END;                  -- devuelve 1 o 0 segun el resultado de la condicion
    EXCEPTION                                                             -- si algo falla, el control pasa a este manejador de errores
        -- COUNT(*) siempre devuelve 0 si no hay coincidencias
        WHEN OTHERS THEN                                                  -- si ocurre: cualquier otro error inesperado
            RAISE_APPLICATION_ERROR(-20999, 'fn_existe_variante: ' || SQLERRM);  -- informa el error -20999: error inesperado
    END fn_existe_variante;                                               -- fin de la funcion

    -- Cantidad de productos de una categoria.
    FUNCTION fn_contar_productos_categoria (                              -- funcion fn_contar_productos_categoria del paquete (recibe parametros)
        p_id_categoria IN NUMBER                                          -- parametro de entrada: id categoria
    ) RETURN NUMBER                                                       -- fin de los parametros; devuelve NUMBER
    AS                                                                    -- empieza la zona de declaraciones
        v_total NUMBER := 0;                                              -- variable local total (NUMBER) (empieza en 0)
    BEGIN                                                                 -- inicia la logica de la funcion
        SELECT COUNT(*) INTO v_total                                      -- cuenta los registros y guarda el resultado en v_total
          FROM producto                                                   -- de la tabla producto
         WHERE id_categoria = p_id_categoria;                             -- solo las filas donde id_categoria = p_id_categoria
        RETURN v_total;                                                   -- devuelve v_total
    EXCEPTION                                                             -- si algo falla, el control pasa a este manejador de errores
        -- COUNT(*) retorna 0 de forma nativa si la categoria aun no tiene productos
        WHEN OTHERS THEN                                                  -- si ocurre: cualquier otro error inesperado
            RAISE_APPLICATION_ERROR(-20999, 'fn_contar_productos_categoria: ' || SQLERRM);  -- informa el error -20999: error inesperado
    END fn_contar_productos_categoria;                                    -- fin de la funcion
END pkg_funciones_catalogo;  -- fin del cuerpo del paquete
/

-- ----------------------------------------------------------------------------------------------------
-- PAQUETE PKG_FUNCIONES_COMPRA: Funciones del modulo compra
-- ----------------------------------------------------------------------------------------------------
CREATE OR REPLACE PACKAGE pkg_funciones_compra AS  -- especificacion del paquete pkg_funciones_compra: lo que se puede llamar desde afuera

    -- Id de un estado por su nombre exacto (NULL si no existe).
    FUNCTION fn_estado_id (                                               -- declara la funcion fn_estado_id
        p_nombre IN VARCHAR2                                              -- parametro de entrada: nombre
    ) RETURN NUMBER;                                                      -- fin de los parametros; devuelve NUMBER

    -- Total del pedido: suma de cantidad x precio_unitario de sus lineas (0 si no hay).
    FUNCTION fn_total_pedido (                                            -- declara la funcion fn_total_pedido
        p_id_pedido IN NUMBER                                             -- parametro de entrada: id pedido
    ) RETURN NUMBER;                                                      -- fin de los parametros; devuelve NUMBER

    -- Indica si la direccion pertenece al usuario (1 = si, 0 = no).
    FUNCTION fn_direccion_es_de_usuario (                                 -- declara la funcion fn_direccion_es_de_usuario
        p_id_direccion IN NUMBER,                                         -- parametro de entrada: id direccion
        p_id_usuario   IN NUMBER                                          -- parametro de entrada: id usuario
    ) RETURN NUMBER;                                                      -- fin de los parametros; devuelve NUMBER

    -- Valida con REGEXP_LIKE el texto personalizado: maximo 500, sin < > ni saltos de linea.
    FUNCTION fn_texto_valido (                                            -- declara la funcion fn_texto_valido
        p_texto IN VARCHAR2                                               -- parametro de entrada: texto
    ) RETURN NUMBER;                                                      -- fin de los parametros; devuelve NUMBER

    -- Valida el cambio de estado del pedido segun el flujo permitido (1 = permitido, 0 = no).
    FUNCTION fn_transicion_valida (                                       -- declara la funcion fn_transicion_valida
        p_actual IN VARCHAR2,                                             -- parametro de entrada: actual
        p_nuevo  IN VARCHAR2                                              -- parametro de entrada: nuevo
    ) RETURN NUMBER;                                                      -- fin de los parametros; devuelve NUMBER
END pkg_funciones_compra;  -- fin de la especificacion
/

CREATE OR REPLACE PACKAGE BODY pkg_funciones_compra AS  -- cuerpo del paquete pkg_funciones_compra: el codigo de cada procedimiento/funcion

    -- Id de un estado por su nombre exacto (NULL si no existe).
    FUNCTION fn_estado_id (                                               -- funcion fn_estado_id del paquete (recibe parametros)
        p_nombre IN VARCHAR2                                              -- parametro de entrada: nombre
    ) RETURN NUMBER                                                       -- fin de los parametros; devuelve NUMBER
    AS                                                                    -- empieza la zona de declaraciones
        v_id estado_pedido.id_estado%TYPE;                                -- variable local id (estado_pedido.id_estado%TYPE)
    BEGIN                                                                 -- inicia la logica de la funcion
        SELECT id_estado                                                  -- consulta columnas: id_estado
          INTO v_id                                                       -- guarda el resultado en v_id
          FROM estado_pedido                                              -- de la tabla estado_pedido
         WHERE nombre_estado = p_nombre;                                  -- solo las filas donde nombre_estado = p_nombre
        RETURN v_id;                                                      -- devuelve v_id
    EXCEPTION                                                             -- si algo falla, el control pasa a este manejador de errores
        WHEN NO_DATA_FOUND THEN                                           -- si ocurre: el registro buscado no existe
            RETURN NULL;                                                  -- devuelve NULL
        WHEN OTHERS THEN                                                  -- si ocurre: cualquier otro error inesperado
            RAISE_APPLICATION_ERROR(-20999, 'fn_estado_id: ' || SQLERRM); -- informa el error -20999: error inesperado
    END fn_estado_id;                                                     -- fin de la funcion

    -- Total del pedido: suma de cantidad x precio_unitario de sus lineas (0 si no hay).
    FUNCTION fn_total_pedido (                                            -- funcion fn_total_pedido del paquete (recibe parametros)
        p_id_pedido IN NUMBER                                             -- parametro de entrada: id pedido
    ) RETURN NUMBER                                                       -- fin de los parametros; devuelve NUMBER
    AS                                                                    -- empieza la zona de declaraciones
        v_total NUMBER(12,2);                                             -- variable local total (NUMBER(12,2))
    BEGIN                                                                 -- inicia la logica de la funcion
        SELECT NVL(SUM(cantidad * precio_unitario), 0)                    -- suma los valores (0 si no hay)
          INTO v_total                                                    -- guarda el resultado en v_total
          FROM detalle_pedido                                             -- de la tabla detalle_pedido
         WHERE id_pedido = p_id_pedido;                                   -- solo las filas donde id_pedido = p_id_pedido
        RETURN v_total;                                                   -- devuelve v_total
    EXCEPTION                                                             -- si algo falla, el control pasa a este manejador de errores
        WHEN OTHERS THEN                                                  -- si ocurre: cualquier otro error inesperado
            RAISE_APPLICATION_ERROR(-20999, 'fn_total_pedido: ' || SQLERRM);  -- informa el error -20999: error inesperado
    END fn_total_pedido;                                                  -- fin de la funcion

    -- Indica si la direccion pertenece al usuario (1 = si, 0 = no).
    FUNCTION fn_direccion_es_de_usuario (                                 -- funcion fn_direccion_es_de_usuario del paquete (recibe parametros)
        p_id_direccion IN NUMBER,                                         -- parametro de entrada: id direccion
        p_id_usuario   IN NUMBER                                          -- parametro de entrada: id usuario
    ) RETURN NUMBER                                                       -- fin de los parametros; devuelve NUMBER
    AS                                                                    -- empieza la zona de declaraciones
        v_cuenta NUMBER;                                                  -- variable local cuenta (NUMBER)
    BEGIN                                                                 -- inicia la logica de la funcion
        SELECT COUNT(*)                                                   -- cuenta los registros
          INTO v_cuenta                                                   -- guarda el resultado en v_cuenta
          FROM direccion_envio                                            -- de la tabla direccion_envio
         WHERE id_direccion = p_id_direccion                              -- solo las filas donde id_direccion = p_id_direccion
           AND id_usuario   = p_id_usuario;                               -- ademas: id_usuario = p_id_usuario
        RETURN CASE WHEN v_cuenta > 0 THEN 1 ELSE 0 END;                  -- devuelve 1 o 0 segun el resultado de la condicion
    EXCEPTION                                                             -- si algo falla, el control pasa a este manejador de errores
        WHEN OTHERS THEN                                                  -- si ocurre: cualquier otro error inesperado
            RAISE_APPLICATION_ERROR(-20999, 'fn_direccion_es_de_usuario: ' || SQLERRM);  -- informa el error -20999: error inesperado
    END fn_direccion_es_de_usuario;                                       -- fin de la funcion

    -- Valida con REGEXP_LIKE el texto personalizado: maximo 500, sin < > ni saltos de linea.
    FUNCTION fn_texto_valido (                                            -- funcion fn_texto_valido del paquete (recibe parametros)
        p_texto IN VARCHAR2                                               -- parametro de entrada: texto
    ) RETURN NUMBER                                                       -- fin de los parametros; devuelve NUMBER
    AS                                                                    -- empieza la zona de declaraciones
        v_invalidos NUMBER;                                               -- variable local invalidos (NUMBER)
    BEGIN                                                                 -- inicia la logica de la funcion
        IF p_texto IS NULL THEN                                           -- si falta algun dato obligatorio
            RETURN 1;                                                     -- devuelve 1
        END IF;                                                           -- fin del IF
        IF LENGTH(p_texto) > 500 THEN                                     -- comprueba: LENGTH(p_texto) > 500
            RETURN 0;                                                     -- devuelve 0
        END IF;                                                           -- fin del IF
        -- REGEXP_LIKE se evalua dentro de una consulta (funciona en cualquier version)
        SELECT COUNT(*)                                                   -- cuenta los registros
          INTO v_invalidos                                                -- guarda el resultado en v_invalidos
          FROM dual                                                       -- tabla DUAL de Oracle (una fila de apoyo)
         WHERE REGEXP_LIKE(p_texto, '[<>[:cntrl:]]');                     -- solo las filas donde REGEXP_LIKE(p_texto, '[<>[:cntrl:]]')
        RETURN CASE WHEN v_invalidos > 0 THEN 0 ELSE 1 END;               -- devuelve 1 o 0 segun el resultado de la condicion
    END fn_texto_valido;                                                  -- fin de la funcion

    -- Valida el cambio de estado del pedido segun el flujo permitido (1 = permitido, 0 = no).
    FUNCTION fn_transicion_valida (                                       -- funcion fn_transicion_valida del paquete (recibe parametros)
        p_actual IN VARCHAR2,                                             -- parametro de entrada: actual
        p_nuevo  IN VARCHAR2                                              -- parametro de entrada: nuevo
    ) RETURN NUMBER                                                       -- fin de los parametros; devuelve NUMBER
    AS                                                                    -- empieza la zona de declaraciones
    BEGIN                                                                 -- inicia la logica de la funcion
        IF p_actual = 'Pendiente' AND p_nuevo IN ('Pagado', 'Cancelado') THEN  -- comprueba: p_actual = 'Pendiente' AND p_nuevo IN ('Pagado', 'Ca...
            RETURN 1;                                                     -- devuelve 1
        ELSIF p_actual = 'Pagado' AND p_nuevo IN ('En preparacion', 'Cancelado') THEN  -- si no se cumple lo anterior, prueba otra condicion
            RETURN 1;                                                     -- devuelve 1
        ELSIF p_actual = 'En preparacion' AND p_nuevo = 'Enviado' THEN    -- si no se cumple lo anterior, prueba otra condicion
            RETURN 1;                                                     -- devuelve 1
        ELSIF p_actual = 'Enviado' AND p_nuevo = 'Entregado' THEN         -- si no se cumple lo anterior, prueba otra condicion
            RETURN 1;                                                     -- devuelve 1
        END IF;                                                           -- fin del IF
        RETURN 0;                                                         -- devuelve 0
    END fn_transicion_valida;                                             -- fin de la funcion
END pkg_funciones_compra;  -- fin del cuerpo del paquete
/

-- ----------------------------------------------------------------------------------------------------
-- PAQUETE PKG_ROL: CRUD de la tabla rol
-- ----------------------------------------------------------------------------------------------------
CREATE OR REPLACE PACKAGE pkg_rol AS  -- especificacion del paquete pkg_rol: lo que se puede llamar desde afuera

    -- Crea un rol y devuelve su id.
    PROCEDURE sp_rol_insertar (                                           -- declara el procedimiento sp_rol_insertar
        p_nombre_rol IN  rol.nombre_rol%TYPE,                             -- parametro de entrada: nombre rol
        p_id_rol     OUT rol.id_rol%TYPE                                  -- parametro de salida: id rol
    );                                                                    -- fin de los parametros

    -- Cambia el nombre de un rol.
    PROCEDURE sp_rol_actualizar (                                         -- declara el procedimiento sp_rol_actualizar
        p_id_rol     IN rol.id_rol%TYPE,                                  -- parametro de entrada: id rol
        p_nombre_rol IN rol.nombre_rol%TYPE                               -- parametro de entrada: nombre rol
    );                                                                    -- fin de los parametros

    -- Elimina un rol (falla si algun usuario lo tiene asignado).
    PROCEDURE sp_rol_eliminar (                                           -- declara el procedimiento sp_rol_eliminar
        p_id_rol IN rol.id_rol%TYPE                                       -- parametro de entrada: id rol
    );                                                                    -- fin de los parametros

    -- Lista todos los roles (SYS_REFCURSOR).
    PROCEDURE sp_rol_listar (                                             -- declara el procedimiento sp_rol_listar
        p_cursor OUT SYS_REFCURSOR                                        -- cursor de salida con el resultado (lo lee quien llama)
    );                                                                    -- fin de los parametros

    -- Nombre de un rol por su id ('N/A' si no existe).
    PROCEDURE sp_rol_obtener (                                            -- declara el procedimiento sp_rol_obtener
        p_id_rol     IN  rol.id_rol%TYPE,                                 -- parametro de entrada: id rol
        p_nombre_rol OUT rol.nombre_rol%TYPE                              -- parametro de salida: nombre rol
    );                                                                    -- fin de los parametros
END pkg_rol;  -- fin de la especificacion
/

CREATE OR REPLACE PACKAGE BODY pkg_rol AS  -- cuerpo del paquete pkg_rol: el codigo de cada procedimiento/funcion

    -- Crea un rol y devuelve su id.
    PROCEDURE sp_rol_insertar (                                           -- procedimiento sp_rol_insertar del paquete (recibe parametros)
        p_nombre_rol IN  rol.nombre_rol%TYPE,                             -- parametro de entrada: nombre rol
        p_id_rol     OUT rol.id_rol%TYPE                                  -- parametro de salida: id rol
    ) IS                                                                  -- fin de los parametros
    BEGIN                                                                 -- inicia la logica del procedimiento
        -- Pide el siguiente numero de la secuencia y lo deja en el parametro de salida
        SELECT seq_rol.NEXTVAL INTO p_id_rol FROM dual;                   -- pide el siguiente numero de la secuencia seq_rol (nuevo id) y guarda el resultado en p_id_rol

        INSERT INTO rol (id_rol, nombre_rol)                              -- inserta un registro en la tabla rol
        VALUES (p_id_rol, p_nombre_rol);                                  -- valores que se guardan

        COMMIT;                                                           -- guarda los cambios de forma permanente
    EXCEPTION                                                             -- si algo falla, el control pasa a este manejador de errores
        WHEN OTHERS THEN                                                  -- si ocurre: cualquier otro error inesperado
            ROLLBACK;   -- deshace el insert si algo falla
            RAISE;      -- vuelve a lanzar el error para que lo vea quien llamo
    END sp_rol_insertar;                                                  -- fin del procedimiento

    -- Cambia el nombre de un rol.
    PROCEDURE sp_rol_actualizar (                                         -- procedimiento sp_rol_actualizar del paquete (recibe parametros)
        p_id_rol     IN rol.id_rol%TYPE,                                  -- parametro de entrada: id rol
        p_nombre_rol IN rol.nombre_rol%TYPE                               -- parametro de entrada: nombre rol
    ) IS                                                                  -- fin de los parametros
    BEGIN                                                                 -- inicia la logica del procedimiento
        UPDATE rol                                                        -- actualiza la tabla rol
        SET nombre_rol = p_nombre_rol                                     -- nuevo valor de nombre_rol
        WHERE id_rol = p_id_rol;     -- nunca olvidar la condicion

        COMMIT;                                                           -- guarda los cambios de forma permanente
    EXCEPTION                                                             -- si algo falla, el control pasa a este manejador de errores
        WHEN OTHERS THEN                                                  -- si ocurre: cualquier otro error inesperado
            ROLLBACK;                                                     -- deshace los cambios para no dejar datos a medias
            RAISE;                                                        -- vuelve a lanzar el error para que lo vea quien llamo
    END sp_rol_actualizar;                                                -- fin del procedimiento

    -- Elimina un rol (falla si algun usuario lo tiene asignado).
    PROCEDURE sp_rol_eliminar (                                           -- procedimiento sp_rol_eliminar del paquete (recibe parametros)
        p_id_rol IN rol.id_rol%TYPE                                       -- parametro de entrada: id rol
    ) IS                                                                  -- fin de los parametros
    BEGIN                                                                 -- inicia la logica del procedimiento
        DELETE FROM rol                                                   -- borra registros de la tabla rol
        WHERE id_rol = p_id_rol;                                          -- solo las filas donde id_rol = p_id_rol

        COMMIT;                                                           -- guarda los cambios de forma permanente
    EXCEPTION                                                             -- si algo falla, el control pasa a este manejador de errores
        WHEN OTHERS THEN                                                  -- si ocurre: cualquier otro error inesperado
            ROLLBACK;                                                     -- deshace los cambios para no dejar datos a medias
            RAISE;                                                        -- vuelve a lanzar el error para que lo vea quien llamo
    END sp_rol_eliminar;                                                  -- fin del procedimiento

    -- Lista todos los roles (SYS_REFCURSOR).
    PROCEDURE sp_rol_listar (                                             -- procedimiento sp_rol_listar del paquete (recibe parametros)
        p_cursor OUT SYS_REFCURSOR                                        -- cursor de salida con el resultado (lo lee quien llama)
    ) IS                                                                  -- fin de los parametros
    BEGIN                                                                 -- inicia la logica del procedimiento
        OPEN p_cursor FOR                                                 -- abre el cursor de salida con la consulta de abajo
            SELECT id_rol, nombre_rol                                     -- consulta columnas: id_rol, nombre_rol
            FROM rol                                                      -- de la tabla rol
            ORDER BY id_rol;                                              -- ordena por id_rol
    END sp_rol_listar;                                                    -- fin del procedimiento

    -- Nombre de un rol por su id ('N/A' si no existe).
    PROCEDURE sp_rol_obtener (                                            -- procedimiento sp_rol_obtener del paquete (recibe parametros)
        p_id_rol     IN  rol.id_rol%TYPE,                                 -- parametro de entrada: id rol
        p_nombre_rol OUT rol.nombre_rol%TYPE                              -- parametro de salida: nombre rol
    ) IS                                                                  -- fin de los parametros
    BEGIN                                                                 -- inicia la logica del procedimiento
        SELECT nombre_rol INTO p_nombre_rol                               -- consulta columnas: nombre_rol y guarda el resultado en p_nombre_rol
        FROM rol                                                          -- de la tabla rol
        WHERE id_rol = p_id_rol;                                          -- solo las filas donde id_rol = p_id_rol
    EXCEPTION                                                             -- si algo falla, el control pasa a este manejador de errores
        WHEN NO_DATA_FOUND THEN                                           -- si ocurre: el registro buscado no existe
            p_nombre_rol := 'N/A';                                        -- guarda en p_nombre_rol: 'N/A'
    END sp_rol_obtener;                                                   -- fin del procedimiento
END pkg_rol;  -- fin del cuerpo del paquete
/

-- ----------------------------------------------------------------------------------------------------
-- PAQUETE PKG_USUARIO: CRUD de la tabla usuario
-- ----------------------------------------------------------------------------------------------------
CREATE OR REPLACE PACKAGE pkg_usuario AS  -- especificacion del paquete pkg_usuario: lo que se puede llamar desde afuera

    -- Registra un usuario y devuelve su id.
    PROCEDURE sp_usuario_insertar (                                       -- declara el procedimiento sp_usuario_insertar
        p_nombre     IN  usuario.nombre%TYPE,                             -- parametro de entrada: nombre
        p_correo     IN  usuario.correo%TYPE,                             -- parametro de entrada: correo
        p_contrasena IN  usuario.contrasena%TYPE,                         -- parametro de entrada: contrasena
        p_id_usuario OUT usuario.id_usuario%TYPE                          -- parametro de salida: id usuario
    );                                                                    -- fin de los parametros

    -- Actualiza nombre y correo (la contrasena tiene su propio procedimiento).
    PROCEDURE sp_usuario_actualizar (                                     -- declara el procedimiento sp_usuario_actualizar
        p_id_usuario IN usuario.id_usuario%TYPE,                          -- parametro de entrada: id usuario
        p_nombre     IN usuario.nombre%TYPE,                              -- parametro de entrada: nombre
        p_correo     IN usuario.correo%TYPE                               -- parametro de entrada: correo
    );                                                                    -- fin de los parametros

    -- Cambia la contrasena (ya cifrada) de un usuario.
    PROCEDURE sp_usuario_cambiar_contrasena (                             -- declara el procedimiento sp_usuario_cambiar_contrasena
        p_id_usuario IN usuario.id_usuario%TYPE,                          -- parametro de entrada: id usuario
        p_contrasena IN usuario.contrasena%TYPE                           -- parametro de entrada: contrasena
    );                                                                    -- fin de los parametros

    -- Elimina un usuario (falla si tiene roles, direcciones o pedidos).
    PROCEDURE sp_usuario_eliminar (                                       -- declara el procedimiento sp_usuario_eliminar
        p_id_usuario IN usuario.id_usuario%TYPE                           -- parametro de entrada: id usuario
    );                                                                    -- fin de los parametros

    -- Lista los usuarios (sin contrasena).
    PROCEDURE sp_usuario_listar (                                         -- declara el procedimiento sp_usuario_listar
        p_cursor OUT SYS_REFCURSOR                                        -- cursor de salida con el resultado (lo lee quien llama)
    );                                                                    -- fin de los parametros

    -- Datos de un usuario por id sin contrasena ('N/A' y NULL si no existe).
    PROCEDURE sp_usuario_obtener (                                        -- declara el procedimiento sp_usuario_obtener
        p_id_usuario     IN  usuario.id_usuario%TYPE,                     -- parametro de entrada: id usuario
        p_nombre         OUT usuario.nombre%TYPE,                         -- parametro de salida: nombre
        p_correo         OUT usuario.correo%TYPE,                         -- parametro de salida: correo
        p_fecha_registro OUT usuario.fecha_registro%TYPE                  -- parametro de salida: fecha registro
    );                                                                    -- fin de los parametros

    -- Busca un usuario por correo para el inicio de sesion (incluye la contrasena cifrada).
    PROCEDURE sp_usuario_obtener_correo (                                 -- declara el procedimiento sp_usuario_obtener_correo
        p_correo     IN  usuario.correo%TYPE,                             -- parametro de entrada: correo
        p_id_usuario OUT usuario.id_usuario%TYPE,                         -- parametro de salida: id usuario
        p_nombre     OUT usuario.nombre%TYPE,                             -- parametro de salida: nombre
        p_contrasena OUT usuario.contrasena%TYPE                          -- parametro de salida: contrasena
    );                                                                    -- fin de los parametros
END pkg_usuario;  -- fin de la especificacion
/

CREATE OR REPLACE PACKAGE BODY pkg_usuario AS  -- cuerpo del paquete pkg_usuario: el codigo de cada procedimiento/funcion

    -- Registra un usuario y devuelve su id.
    PROCEDURE sp_usuario_insertar (                                       -- procedimiento sp_usuario_insertar del paquete (recibe parametros)
        p_nombre     IN  usuario.nombre%TYPE,                             -- parametro de entrada: nombre
        p_correo     IN  usuario.correo%TYPE,                             -- parametro de entrada: correo
        p_contrasena IN  usuario.contrasena%TYPE,                         -- parametro de entrada: contrasena
        p_id_usuario OUT usuario.id_usuario%TYPE                          -- parametro de salida: id usuario
    ) IS                                                                  -- fin de los parametros
    BEGIN                                                                 -- inicia la logica del procedimiento
        SELECT seq_usuario.NEXTVAL INTO p_id_usuario FROM dual;           -- pide el siguiente numero de la secuencia seq_usuario (nuevo id) y guarda el resultado en p_id_usuario

        -- fecha_registro no se envia: la tabla pone SYSDATE por defecto
        INSERT INTO usuario (id_usuario, nombre, correo, contrasena)      -- inserta un registro en la tabla usuario
        VALUES (p_id_usuario, p_nombre, p_correo, p_contrasena);          -- valores que se guardan

        COMMIT;                                                           -- guarda los cambios de forma permanente
    EXCEPTION                                                             -- si algo falla, el control pasa a este manejador de errores
        WHEN OTHERS THEN                                                  -- si ocurre: cualquier otro error inesperado
            ROLLBACK;                                                     -- deshace los cambios para no dejar datos a medias
            RAISE;                                                        -- vuelve a lanzar el error para que lo vea quien llamo
    END sp_usuario_insertar;                                              -- fin del procedimiento

    -- Actualiza nombre y correo (la contrasena tiene su propio procedimiento).
    PROCEDURE sp_usuario_actualizar (                                     -- procedimiento sp_usuario_actualizar del paquete (recibe parametros)
        p_id_usuario IN usuario.id_usuario%TYPE,                          -- parametro de entrada: id usuario
        p_nombre     IN usuario.nombre%TYPE,                              -- parametro de entrada: nombre
        p_correo     IN usuario.correo%TYPE                               -- parametro de entrada: correo
    ) IS                                                                  -- fin de los parametros
    BEGIN                                                                 -- inicia la logica del procedimiento
        UPDATE usuario                                                    -- actualiza la tabla usuario
        SET nombre = p_nombre,                                            -- nuevo valor de nombre
            correo = p_correo                                             -- nuevo valor de correo
        WHERE id_usuario = p_id_usuario;                                  -- solo las filas donde id_usuario = p_id_usuario

        COMMIT;                                                           -- guarda los cambios de forma permanente
    EXCEPTION                                                             -- si algo falla, el control pasa a este manejador de errores
        WHEN OTHERS THEN                                                  -- si ocurre: cualquier otro error inesperado
            ROLLBACK;                                                     -- deshace los cambios para no dejar datos a medias
            RAISE;                                                        -- vuelve a lanzar el error para que lo vea quien llamo
    END sp_usuario_actualizar;                                            -- fin del procedimiento

    -- Cambia la contrasena (ya cifrada) de un usuario.
    PROCEDURE sp_usuario_cambiar_contrasena (                             -- procedimiento sp_usuario_cambiar_contrasena del paquete (recibe parametros)
        p_id_usuario IN usuario.id_usuario%TYPE,                          -- parametro de entrada: id usuario
        p_contrasena IN usuario.contrasena%TYPE                           -- parametro de entrada: contrasena
    ) IS                                                                  -- fin de los parametros
    BEGIN                                                                 -- inicia la logica del procedimiento
        UPDATE usuario                                                    -- actualiza la tabla usuario
        SET contrasena = p_contrasena                                     -- nuevo valor de contrasena
        WHERE id_usuario = p_id_usuario;                                  -- solo las filas donde id_usuario = p_id_usuario

        COMMIT;                                                           -- guarda los cambios de forma permanente
    EXCEPTION                                                             -- si algo falla, el control pasa a este manejador de errores
        WHEN OTHERS THEN                                                  -- si ocurre: cualquier otro error inesperado
            ROLLBACK;                                                     -- deshace los cambios para no dejar datos a medias
            RAISE;                                                        -- vuelve a lanzar el error para que lo vea quien llamo
    END sp_usuario_cambiar_contrasena;                                    -- fin del procedimiento

    -- Elimina un usuario (falla si tiene roles, direcciones o pedidos).
    PROCEDURE sp_usuario_eliminar (                                       -- procedimiento sp_usuario_eliminar del paquete (recibe parametros)
        p_id_usuario IN usuario.id_usuario%TYPE                           -- parametro de entrada: id usuario
    ) IS                                                                  -- fin de los parametros
    BEGIN                                                                 -- inicia la logica del procedimiento
        DELETE FROM usuario                                               -- borra registros de la tabla usuario
        WHERE id_usuario = p_id_usuario;                                  -- solo las filas donde id_usuario = p_id_usuario

        COMMIT;                                                           -- guarda los cambios de forma permanente
    EXCEPTION                                                             -- si algo falla, el control pasa a este manejador de errores
        WHEN OTHERS THEN                                                  -- si ocurre: cualquier otro error inesperado
            ROLLBACK;                                                     -- deshace los cambios para no dejar datos a medias
            RAISE;                                                        -- vuelve a lanzar el error para que lo vea quien llamo
    END sp_usuario_eliminar;                                              -- fin del procedimiento

    -- Lista los usuarios (sin contrasena).
    PROCEDURE sp_usuario_listar (                                         -- procedimiento sp_usuario_listar del paquete (recibe parametros)
        p_cursor OUT SYS_REFCURSOR                                        -- cursor de salida con el resultado (lo lee quien llama)
    ) IS                                                                  -- fin de los parametros
    BEGIN                                                                 -- inicia la logica del procedimiento
        OPEN p_cursor FOR                                                 -- abre el cursor de salida con la consulta de abajo
            SELECT id_usuario, nombre, correo, fecha_registro             -- consulta columnas: id_usuario, nombre, correo, fecha_registro
            FROM usuario                                                  -- de la tabla usuario
            ORDER BY id_usuario;                                          -- ordena por id_usuario
    END sp_usuario_listar;                                                -- fin del procedimiento

    -- Datos de un usuario por id sin contrasena ('N/A' y NULL si no existe).
    PROCEDURE sp_usuario_obtener (                                        -- procedimiento sp_usuario_obtener del paquete (recibe parametros)
        p_id_usuario     IN  usuario.id_usuario%TYPE,                     -- parametro de entrada: id usuario
        p_nombre         OUT usuario.nombre%TYPE,                         -- parametro de salida: nombre
        p_correo         OUT usuario.correo%TYPE,                         -- parametro de salida: correo
        p_fecha_registro OUT usuario.fecha_registro%TYPE                  -- parametro de salida: fecha registro
    ) IS                                                                  -- fin de los parametros
    BEGIN                                                                 -- inicia la logica del procedimiento
        SELECT nombre, correo, fecha_registro                             -- consulta columnas: nombre, correo, fecha_registro
        INTO p_nombre, p_correo, p_fecha_registro                         -- guarda el resultado en p_nombre, p_correo, p_fecha_registro
        FROM usuario                                                      -- de la tabla usuario
        WHERE id_usuario = p_id_usuario;                                  -- solo las filas donde id_usuario = p_id_usuario
    EXCEPTION                                                             -- si algo falla, el control pasa a este manejador de errores
        WHEN NO_DATA_FOUND THEN                                           -- si ocurre: el registro buscado no existe
            p_nombre         := 'N/A';                                    -- guarda en p_nombre: 'N/A'
            p_correo         := 'N/A';                                    -- guarda en p_correo: 'N/A'
            p_fecha_registro := NULL;                                     -- guarda en p_fecha_registro: NULL
    END sp_usuario_obtener;                                               -- fin del procedimiento

    -- Busca un usuario por correo para el inicio de sesion (incluye la contrasena cifrada).
    PROCEDURE sp_usuario_obtener_correo (                                 -- procedimiento sp_usuario_obtener_correo del paquete (recibe parametros)
        p_correo     IN  usuario.correo%TYPE,                             -- parametro de entrada: correo
        p_id_usuario OUT usuario.id_usuario%TYPE,                         -- parametro de salida: id usuario
        p_nombre     OUT usuario.nombre%TYPE,                             -- parametro de salida: nombre
        p_contrasena OUT usuario.contrasena%TYPE                          -- parametro de salida: contrasena
    ) IS                                                                  -- fin de los parametros
    BEGIN                                                                 -- inicia la logica del procedimiento
        SELECT id_usuario, nombre, contrasena                             -- consulta columnas: id_usuario, nombre, contrasena
        INTO p_id_usuario, p_nombre, p_contrasena                         -- guarda el resultado en p_id_usuario, p_nombre, p_contrasena
        FROM usuario                                                      -- de la tabla usuario
        WHERE LOWER(correo) = LOWER(p_correo);                            -- solo las filas donde LOWER(correo) = LOWER(p_correo)
    EXCEPTION                                                             -- si algo falla, el control pasa a este manejador de errores
        WHEN NO_DATA_FOUND THEN                                           -- si ocurre: el registro buscado no existe
            p_id_usuario := NULL;                                         -- guarda en p_id_usuario: NULL
            p_nombre     := 'N/A';                                        -- guarda en p_nombre: 'N/A'
            p_contrasena := 'N/A';                                        -- guarda en p_contrasena: 'N/A'
    END sp_usuario_obtener_correo;                                        -- fin del procedimiento
END pkg_usuario;  -- fin del cuerpo del paquete
/

-- ----------------------------------------------------------------------------------------------------
-- PAQUETE PKG_USUARIO_ROL: CRUD de la tabla usuario_rol
-- ----------------------------------------------------------------------------------------------------
CREATE OR REPLACE PACKAGE pkg_usuario_rol AS  -- especificacion del paquete pkg_usuario_rol: lo que se puede llamar desde afuera

    -- Asigna un rol a un usuario.
    PROCEDURE sp_usuario_rol_insertar (                                   -- declara el procedimiento sp_usuario_rol_insertar
        p_id_usuario IN usuario_rol.id_usuario%TYPE,                      -- parametro de entrada: id usuario
        p_id_rol     IN usuario_rol.id_rol%TYPE                           -- parametro de entrada: id rol
    );                                                                    -- fin de los parametros

    -- Cambia un rol del usuario por otro.
    PROCEDURE sp_usuario_rol_actualizar (                                 -- declara el procedimiento sp_usuario_rol_actualizar
        p_id_usuario    IN usuario_rol.id_usuario%TYPE,                   -- parametro de entrada: id usuario
        p_id_rol_actual IN usuario_rol.id_rol%TYPE,                       -- parametro de entrada: id rol actual
        p_id_rol_nuevo  IN usuario_rol.id_rol%TYPE                        -- parametro de entrada: id rol nuevo
    );                                                                    -- fin de los parametros

    -- Quita un rol a un usuario.
    PROCEDURE sp_usuario_rol_eliminar (                                   -- declara el procedimiento sp_usuario_rol_eliminar
        p_id_usuario IN usuario_rol.id_usuario%TYPE,                      -- parametro de entrada: id usuario
        p_id_rol     IN usuario_rol.id_rol%TYPE                           -- parametro de entrada: id rol
    );                                                                    -- fin de los parametros

    -- Lista todas las asignaciones con los nombres (usa JOIN).
    PROCEDURE sp_usuario_rol_listar (                                     -- declara el procedimiento sp_usuario_rol_listar
        p_cursor OUT SYS_REFCURSOR                                        -- cursor de salida con el resultado (lo lee quien llama)
    );                                                                    -- fin de los parametros

    -- Lista los roles de un usuario.
    PROCEDURE sp_usuario_rol_listar_usuario (                             -- declara el procedimiento sp_usuario_rol_listar_usuario
        p_id_usuario IN  usuario_rol.id_usuario%TYPE,                     -- parametro de entrada: id usuario
        p_cursor     OUT SYS_REFCURSOR                                    -- cursor de salida con el resultado (lo lee quien llama)
    );                                                                    -- fin de los parametros
END pkg_usuario_rol;  -- fin de la especificacion
/

CREATE OR REPLACE PACKAGE BODY pkg_usuario_rol AS  -- cuerpo del paquete pkg_usuario_rol: el codigo de cada procedimiento/funcion

    -- Asigna un rol a un usuario.
    PROCEDURE sp_usuario_rol_insertar (                                   -- procedimiento sp_usuario_rol_insertar del paquete (recibe parametros)
        p_id_usuario IN usuario_rol.id_usuario%TYPE,                      -- parametro de entrada: id usuario
        p_id_rol     IN usuario_rol.id_rol%TYPE                           -- parametro de entrada: id rol
    ) IS                                                                  -- fin de los parametros
    BEGIN                                                                 -- inicia la logica del procedimiento
        INSERT INTO usuario_rol (id_usuario, id_rol)                      -- inserta un registro en la tabla usuario_rol
        VALUES (p_id_usuario, p_id_rol);                                  -- valores que se guardan

        COMMIT;                                                           -- guarda los cambios de forma permanente
    EXCEPTION                                                             -- si algo falla, el control pasa a este manejador de errores
        WHEN OTHERS THEN                                                  -- si ocurre: cualquier otro error inesperado
            ROLLBACK;                                                     -- deshace los cambios para no dejar datos a medias
            RAISE;                                                        -- vuelve a lanzar el error para que lo vea quien llamo
    END sp_usuario_rol_insertar;                                          -- fin del procedimiento

    -- Cambia un rol del usuario por otro.
    PROCEDURE sp_usuario_rol_actualizar (                                 -- procedimiento sp_usuario_rol_actualizar del paquete (recibe parametros)
        p_id_usuario    IN usuario_rol.id_usuario%TYPE,                   -- parametro de entrada: id usuario
        p_id_rol_actual IN usuario_rol.id_rol%TYPE,                       -- parametro de entrada: id rol actual
        p_id_rol_nuevo  IN usuario_rol.id_rol%TYPE                        -- parametro de entrada: id rol nuevo
    ) IS                                                                  -- fin de los parametros
    BEGIN                                                                 -- inicia la logica del procedimiento
        UPDATE usuario_rol                                                -- actualiza la tabla usuario_rol
        SET id_rol = p_id_rol_nuevo                                       -- nuevo valor de id_rol
        WHERE id_usuario = p_id_usuario                                   -- solo las filas donde id_usuario = p_id_usuario
          AND id_rol     = p_id_rol_actual;                               -- ademas: id_rol = p_id_rol_actual

        COMMIT;                                                           -- guarda los cambios de forma permanente
    EXCEPTION                                                             -- si algo falla, el control pasa a este manejador de errores
        WHEN OTHERS THEN                                                  -- si ocurre: cualquier otro error inesperado
            ROLLBACK;                                                     -- deshace los cambios para no dejar datos a medias
            RAISE;                                                        -- vuelve a lanzar el error para que lo vea quien llamo
    END sp_usuario_rol_actualizar;                                        -- fin del procedimiento

    -- Quita un rol a un usuario.
    PROCEDURE sp_usuario_rol_eliminar (                                   -- procedimiento sp_usuario_rol_eliminar del paquete (recibe parametros)
        p_id_usuario IN usuario_rol.id_usuario%TYPE,                      -- parametro de entrada: id usuario
        p_id_rol     IN usuario_rol.id_rol%TYPE                           -- parametro de entrada: id rol
    ) IS                                                                  -- fin de los parametros
    BEGIN                                                                 -- inicia la logica del procedimiento
        DELETE FROM usuario_rol                                           -- borra registros de la tabla usuario_rol
        WHERE id_usuario = p_id_usuario                                   -- solo las filas donde id_usuario = p_id_usuario
          AND id_rol     = p_id_rol;                                      -- ademas: id_rol = p_id_rol

        COMMIT;                                                           -- guarda los cambios de forma permanente
    EXCEPTION                                                             -- si algo falla, el control pasa a este manejador de errores
        WHEN OTHERS THEN                                                  -- si ocurre: cualquier otro error inesperado
            ROLLBACK;                                                     -- deshace los cambios para no dejar datos a medias
            RAISE;                                                        -- vuelve a lanzar el error para que lo vea quien llamo
    END sp_usuario_rol_eliminar;                                          -- fin del procedimiento

    -- Lista todas las asignaciones con los nombres (usa JOIN).
    PROCEDURE sp_usuario_rol_listar (                                     -- procedimiento sp_usuario_rol_listar del paquete (recibe parametros)
        p_cursor OUT SYS_REFCURSOR                                        -- cursor de salida con el resultado (lo lee quien llama)
    ) IS                                                                  -- fin de los parametros
    BEGIN                                                                 -- inicia la logica del procedimiento
        OPEN p_cursor FOR                                                 -- abre el cursor de salida con la consulta de abajo
            SELECT ur.id_usuario, u.nombre, ur.id_rol, r.nombre_rol       -- consulta columnas: id_usuario, nombre, id_rol, nombre_rol
            FROM usuario_rol ur                                           -- de la tabla usuario_rol (alias ur)
            INNER JOIN usuario u ON u.id_usuario = ur.id_usuario          -- une con la tabla usuario para traer sus datos
            INNER JOIN rol r     ON r.id_rol     = ur.id_rol              -- une con la tabla rol para traer sus datos
            ORDER BY ur.id_usuario, ur.id_rol;                            -- ordena por ur.id_usuario, ur.id_rol
    END sp_usuario_rol_listar;                                            -- fin del procedimiento

    -- Lista los roles de un usuario.
    PROCEDURE sp_usuario_rol_listar_usuario (                             -- procedimiento sp_usuario_rol_listar_usuario del paquete (recibe parametros)
        p_id_usuario IN  usuario_rol.id_usuario%TYPE,                     -- parametro de entrada: id usuario
        p_cursor     OUT SYS_REFCURSOR                                    -- cursor de salida con el resultado (lo lee quien llama)
    ) IS                                                                  -- fin de los parametros
    BEGIN                                                                 -- inicia la logica del procedimiento
        OPEN p_cursor FOR                                                 -- abre el cursor de salida con la consulta de abajo
            SELECT ur.id_rol, r.nombre_rol                                -- consulta columnas: id_rol, nombre_rol
            FROM usuario_rol ur                                           -- de la tabla usuario_rol (alias ur)
            INNER JOIN rol r ON r.id_rol = ur.id_rol                      -- une con la tabla rol para traer sus datos
            WHERE ur.id_usuario = p_id_usuario                            -- solo las filas donde ur.id_usuario = p_id_usuario
            ORDER BY ur.id_rol;                                           -- ordena por ur.id_rol
    END sp_usuario_rol_listar_usuario;                                    -- fin del procedimiento
END pkg_usuario_rol;  -- fin del cuerpo del paquete
/

-- ----------------------------------------------------------------------------------------------------
-- PAQUETE PKG_DIRECCION_ENVIO: CRUD de la tabla direccion_envio
-- ----------------------------------------------------------------------------------------------------
CREATE OR REPLACE PACKAGE pkg_direccion_envio AS  -- especificacion del paquete pkg_direccion_envio: lo que se puede llamar desde afuera

    -- Registra una direccion de envio para un usuario y devuelve su id.
    PROCEDURE sp_direccion_insertar (                                     -- declara el procedimiento sp_direccion_insertar
        p_id_usuario    IN  direccion_envio.id_usuario%TYPE,              -- parametro de entrada: id usuario
        p_provincia     IN  direccion_envio.provincia%TYPE,               -- parametro de entrada: provincia
        p_canton        IN  direccion_envio.canton%TYPE,                  -- parametro de entrada: canton
        p_distrito      IN  direccion_envio.distrito%TYPE,                -- parametro de entrada: distrito
        p_senas_exactas IN  direccion_envio.senas_exactas%TYPE,           -- parametro de entrada: senas exactas
        p_codigo_postal IN  direccion_envio.codigo_postal%TYPE,           -- parametro de entrada: codigo postal
        p_id_direccion  OUT direccion_envio.id_direccion%TYPE             -- parametro de salida: id direccion
    );                                                                    -- fin de los parametros

    -- Actualiza los datos de una direccion (el dueno no cambia).
    PROCEDURE sp_direccion_actualizar (                                   -- declara el procedimiento sp_direccion_actualizar
        p_id_direccion  IN direccion_envio.id_direccion%TYPE,             -- parametro de entrada: id direccion
        p_provincia     IN direccion_envio.provincia%TYPE,                -- parametro de entrada: provincia
        p_canton        IN direccion_envio.canton%TYPE,                   -- parametro de entrada: canton
        p_distrito      IN direccion_envio.distrito%TYPE,                 -- parametro de entrada: distrito
        p_senas_exactas IN direccion_envio.senas_exactas%TYPE,            -- parametro de entrada: senas exactas
        p_codigo_postal IN direccion_envio.codigo_postal%TYPE             -- parametro de entrada: codigo postal
    );                                                                    -- fin de los parametros

    -- Elimina una direccion (falla si algun pedido la usa).
    PROCEDURE sp_direccion_eliminar (                                     -- declara el procedimiento sp_direccion_eliminar
        p_id_direccion IN direccion_envio.id_direccion%TYPE               -- parametro de entrada: id direccion
    );                                                                    -- fin de los parametros

    -- Lista todas las direcciones.
    PROCEDURE sp_direccion_listar (                                       -- declara el procedimiento sp_direccion_listar
        p_cursor OUT SYS_REFCURSOR                                        -- cursor de salida con el resultado (lo lee quien llama)
    );                                                                    -- fin de los parametros

    -- Datos de una direccion por id ('N/A' y NULL si no existe).
    PROCEDURE sp_direccion_obtener (                                      -- declara el procedimiento sp_direccion_obtener
        p_id_direccion  IN  direccion_envio.id_direccion%TYPE,            -- parametro de entrada: id direccion
        p_id_usuario    OUT direccion_envio.id_usuario%TYPE,              -- parametro de salida: id usuario
        p_provincia     OUT direccion_envio.provincia%TYPE,               -- parametro de salida: provincia
        p_canton        OUT direccion_envio.canton%TYPE,                  -- parametro de salida: canton
        p_distrito      OUT direccion_envio.distrito%TYPE,                -- parametro de salida: distrito
        p_senas_exactas OUT direccion_envio.senas_exactas%TYPE,           -- parametro de salida: senas exactas
        p_codigo_postal OUT direccion_envio.codigo_postal%TYPE            -- parametro de salida: codigo postal
    );                                                                    -- fin de los parametros

    -- Lista las direcciones de un usuario.
    PROCEDURE sp_direccion_listar_usuario (                               -- declara el procedimiento sp_direccion_listar_usuario
        p_id_usuario IN  direccion_envio.id_usuario%TYPE,                 -- parametro de entrada: id usuario
        p_cursor     OUT SYS_REFCURSOR                                    -- cursor de salida con el resultado (lo lee quien llama)
    );                                                                    -- fin de los parametros
END pkg_direccion_envio;  -- fin de la especificacion
/

CREATE OR REPLACE PACKAGE BODY pkg_direccion_envio AS  -- cuerpo del paquete pkg_direccion_envio: el codigo de cada procedimiento/funcion

    -- Registra una direccion de envio para un usuario y devuelve su id.
    PROCEDURE sp_direccion_insertar (                                     -- procedimiento sp_direccion_insertar del paquete (recibe parametros)
        p_id_usuario    IN  direccion_envio.id_usuario%TYPE,              -- parametro de entrada: id usuario
        p_provincia     IN  direccion_envio.provincia%TYPE,               -- parametro de entrada: provincia
        p_canton        IN  direccion_envio.canton%TYPE,                  -- parametro de entrada: canton
        p_distrito      IN  direccion_envio.distrito%TYPE,                -- parametro de entrada: distrito
        p_senas_exactas IN  direccion_envio.senas_exactas%TYPE,           -- parametro de entrada: senas exactas
        p_codigo_postal IN  direccion_envio.codigo_postal%TYPE,           -- parametro de entrada: codigo postal
        p_id_direccion  OUT direccion_envio.id_direccion%TYPE             -- parametro de salida: id direccion
    ) IS                                                                  -- fin de los parametros
    BEGIN                                                                 -- inicia la logica del procedimiento
        SELECT seq_direccion_envio.NEXTVAL INTO p_id_direccion FROM dual; -- pide el siguiente numero de la secuencia seq_direccion_envio (nuevo id) y guarda el resultado en p_id_direccion

        INSERT INTO direccion_envio                                       -- inserta un registro en la tabla direccion_envio
            (id_direccion, id_usuario, provincia, canton, distrito, senas_exactas, codigo_postal)  -- columnas que se llenan
        VALUES                                                            -- valores que se guardan
            (p_id_direccion, p_id_usuario, p_provincia, p_canton, p_distrito, p_senas_exactas, p_codigo_postal);  -- resto de los valores que se guardan

        COMMIT;                                                           -- guarda los cambios de forma permanente
    EXCEPTION                                                             -- si algo falla, el control pasa a este manejador de errores
        WHEN OTHERS THEN                                                  -- si ocurre: cualquier otro error inesperado
            ROLLBACK;                                                     -- deshace los cambios para no dejar datos a medias
            RAISE;                                                        -- vuelve a lanzar el error para que lo vea quien llamo
    END sp_direccion_insertar;                                            -- fin del procedimiento

    -- Actualiza los datos de una direccion (el dueno no cambia).
    PROCEDURE sp_direccion_actualizar (                                   -- procedimiento sp_direccion_actualizar del paquete (recibe parametros)
        p_id_direccion  IN direccion_envio.id_direccion%TYPE,             -- parametro de entrada: id direccion
        p_provincia     IN direccion_envio.provincia%TYPE,                -- parametro de entrada: provincia
        p_canton        IN direccion_envio.canton%TYPE,                   -- parametro de entrada: canton
        p_distrito      IN direccion_envio.distrito%TYPE,                 -- parametro de entrada: distrito
        p_senas_exactas IN direccion_envio.senas_exactas%TYPE,            -- parametro de entrada: senas exactas
        p_codigo_postal IN direccion_envio.codigo_postal%TYPE             -- parametro de entrada: codigo postal
    ) IS                                                                  -- fin de los parametros
    BEGIN                                                                 -- inicia la logica del procedimiento
        UPDATE direccion_envio                                            -- actualiza la tabla direccion_envio
        SET provincia     = p_provincia,                                  -- nuevo valor de provincia
            canton        = p_canton,                                     -- nuevo valor de canton
            distrito      = p_distrito,                                   -- nuevo valor de distrito
            senas_exactas = p_senas_exactas,                              -- nuevo valor de senas_exactas
            codigo_postal = p_codigo_postal                               -- nuevo valor de codigo_postal
        WHERE id_direccion = p_id_direccion;                              -- solo las filas donde id_direccion = p_id_direccion

        COMMIT;                                                           -- guarda los cambios de forma permanente
    EXCEPTION                                                             -- si algo falla, el control pasa a este manejador de errores
        WHEN OTHERS THEN                                                  -- si ocurre: cualquier otro error inesperado
            ROLLBACK;                                                     -- deshace los cambios para no dejar datos a medias
            RAISE;                                                        -- vuelve a lanzar el error para que lo vea quien llamo
    END sp_direccion_actualizar;                                          -- fin del procedimiento

    -- Elimina una direccion (falla si algun pedido la usa).
    PROCEDURE sp_direccion_eliminar (                                     -- procedimiento sp_direccion_eliminar del paquete (recibe parametros)
        p_id_direccion IN direccion_envio.id_direccion%TYPE               -- parametro de entrada: id direccion
    ) IS                                                                  -- fin de los parametros
    BEGIN                                                                 -- inicia la logica del procedimiento
        DELETE FROM direccion_envio                                       -- borra registros de la tabla direccion_envio
        WHERE id_direccion = p_id_direccion;                              -- solo las filas donde id_direccion = p_id_direccion

        COMMIT;                                                           -- guarda los cambios de forma permanente
    EXCEPTION                                                             -- si algo falla, el control pasa a este manejador de errores
        WHEN OTHERS THEN                                                  -- si ocurre: cualquier otro error inesperado
            ROLLBACK;                                                     -- deshace los cambios para no dejar datos a medias
            RAISE;                                                        -- vuelve a lanzar el error para que lo vea quien llamo
    END sp_direccion_eliminar;                                            -- fin del procedimiento

    -- Lista todas las direcciones.
    PROCEDURE sp_direccion_listar (                                       -- procedimiento sp_direccion_listar del paquete (recibe parametros)
        p_cursor OUT SYS_REFCURSOR                                        -- cursor de salida con el resultado (lo lee quien llama)
    ) IS                                                                  -- fin de los parametros
    BEGIN                                                                 -- inicia la logica del procedimiento
        OPEN p_cursor FOR                                                 -- abre el cursor de salida con la consulta de abajo
            SELECT id_direccion, id_usuario, provincia, canton, distrito, -- consulta columnas: id_direccion, id_usuario, provincia, canton, dist...
                   senas_exactas, codigo_postal                           -- columnas: senas_exactas, codigo_postal
            FROM direccion_envio                                          -- de la tabla direccion_envio
            ORDER BY id_direccion;                                        -- ordena por id_direccion
    END sp_direccion_listar;                                              -- fin del procedimiento

    -- Datos de una direccion por id ('N/A' y NULL si no existe).
    PROCEDURE sp_direccion_obtener (                                      -- procedimiento sp_direccion_obtener del paquete (recibe parametros)
        p_id_direccion  IN  direccion_envio.id_direccion%TYPE,            -- parametro de entrada: id direccion
        p_id_usuario    OUT direccion_envio.id_usuario%TYPE,              -- parametro de salida: id usuario
        p_provincia     OUT direccion_envio.provincia%TYPE,               -- parametro de salida: provincia
        p_canton        OUT direccion_envio.canton%TYPE,                  -- parametro de salida: canton
        p_distrito      OUT direccion_envio.distrito%TYPE,                -- parametro de salida: distrito
        p_senas_exactas OUT direccion_envio.senas_exactas%TYPE,           -- parametro de salida: senas exactas
        p_codigo_postal OUT direccion_envio.codigo_postal%TYPE            -- parametro de salida: codigo postal
    ) IS                                                                  -- fin de los parametros
    BEGIN                                                                 -- inicia la logica del procedimiento
        SELECT id_usuario, provincia, canton, distrito, senas_exactas, codigo_postal  -- consulta columnas: id_usuario, provincia, canton, distrito, senas_ex...
        INTO p_id_usuario, p_provincia, p_canton, p_distrito, p_senas_exactas, p_codigo_postal  -- guarda el resultado en p_id_usuario, p_provincia, p_canton,...
        FROM direccion_envio                                              -- de la tabla direccion_envio
        WHERE id_direccion = p_id_direccion;                              -- solo las filas donde id_direccion = p_id_direccion
    EXCEPTION                                                             -- si algo falla, el control pasa a este manejador de errores
        WHEN NO_DATA_FOUND THEN                                           -- si ocurre: el registro buscado no existe
            p_id_usuario    := NULL;                                      -- guarda en p_id_usuario: NULL
            p_provincia     := 'N/A';                                     -- guarda en p_provincia: 'N/A'
            p_canton        := 'N/A';                                     -- guarda en p_canton: 'N/A'
            p_distrito      := 'N/A';                                     -- guarda en p_distrito: 'N/A'
            p_senas_exactas := 'N/A';                                     -- guarda en p_senas_exactas: 'N/A'
            p_codigo_postal := 'N/A';                                     -- guarda en p_codigo_postal: 'N/A'
    END sp_direccion_obtener;                                             -- fin del procedimiento

    -- Lista las direcciones de un usuario.
    PROCEDURE sp_direccion_listar_usuario (                               -- procedimiento sp_direccion_listar_usuario del paquete (recibe parametros)
        p_id_usuario IN  direccion_envio.id_usuario%TYPE,                 -- parametro de entrada: id usuario
        p_cursor     OUT SYS_REFCURSOR                                    -- cursor de salida con el resultado (lo lee quien llama)
    ) IS                                                                  -- fin de los parametros
    BEGIN                                                                 -- inicia la logica del procedimiento
        OPEN p_cursor FOR                                                 -- abre el cursor de salida con la consulta de abajo
            SELECT id_direccion, provincia, canton, distrito,             -- consulta columnas: id_direccion, provincia, canton, distrito
                   senas_exactas, codigo_postal                           -- columnas: senas_exactas, codigo_postal
            FROM direccion_envio                                          -- de la tabla direccion_envio
            WHERE id_usuario = p_id_usuario                               -- solo las filas donde id_usuario = p_id_usuario
            ORDER BY id_direccion;                                        -- ordena por id_direccion
    END sp_direccion_listar_usuario;                                      -- fin del procedimiento
END pkg_direccion_envio;  -- fin del cuerpo del paquete
/

-- ----------------------------------------------------------------------------------------------------
-- PAQUETE PKG_FACTURA: CRUD de la tabla factura
-- ----------------------------------------------------------------------------------------------------
CREATE OR REPLACE PACKAGE pkg_factura AS  -- especificacion del paquete pkg_factura: lo que se puede llamar desde afuera

    -- Inserta una factura con los montos indicados y devuelve su id.
    PROCEDURE sp_factura_insertar (                                       -- declara el procedimiento sp_factura_insertar
        p_id_pedido   IN  factura.id_pedido%TYPE,                         -- parametro de entrada: id pedido
        p_subtotal    IN  factura.subtotal%TYPE,                          -- parametro de entrada: subtotal
        p_impuesto    IN  factura.impuesto%TYPE,                          -- parametro de entrada: impuesto
        p_monto_total IN  factura.monto_total%TYPE,                       -- parametro de entrada: monto total
        p_id_factura  OUT factura.id_factura%TYPE                         -- parametro de salida: id factura
    );                                                                    -- fin de los parametros

    -- Genera la factura de un pedido: subtotal = monto del pedido, IVA 13% y total.
    PROCEDURE sp_factura_generar (                                        -- declara el procedimiento sp_factura_generar
        p_id_pedido  IN  pedido.id_pedido%TYPE,                           -- parametro de entrada: id pedido
        p_id_factura OUT factura.id_factura%TYPE                          -- parametro de salida: id factura
    );                                                                    -- fin de los parametros

    -- Actualiza los montos de una factura.
    PROCEDURE sp_factura_actualizar (                                     -- declara el procedimiento sp_factura_actualizar
        p_id_factura  IN factura.id_factura%TYPE,                         -- parametro de entrada: id factura
        p_subtotal    IN factura.subtotal%TYPE,                           -- parametro de entrada: subtotal
        p_impuesto    IN factura.impuesto%TYPE,                           -- parametro de entrada: impuesto
        p_monto_total IN factura.monto_total%TYPE                         -- parametro de entrada: monto total
    );                                                                    -- fin de los parametros

    -- Elimina una factura.
    PROCEDURE sp_factura_eliminar (                                       -- declara el procedimiento sp_factura_eliminar
        p_id_factura IN factura.id_factura%TYPE                           -- parametro de entrada: id factura
    );                                                                    -- fin de los parametros

    -- Lista todas las facturas.
    PROCEDURE sp_factura_listar (                                         -- declara el procedimiento sp_factura_listar
        p_cursor OUT SYS_REFCURSOR                                        -- cursor de salida con el resultado (lo lee quien llama)
    );                                                                    -- fin de los parametros

    -- Datos de una factura por id (NULL si no existe).
    PROCEDURE sp_factura_obtener (                                        -- declara el procedimiento sp_factura_obtener
        p_id_factura    IN  factura.id_factura%TYPE,                      -- parametro de entrada: id factura
        p_id_pedido     OUT factura.id_pedido%TYPE,                       -- parametro de salida: id pedido
        p_fecha_emision OUT factura.fecha_emision%TYPE,                   -- parametro de salida: fecha emision
        p_subtotal      OUT factura.subtotal%TYPE,                        -- parametro de salida: subtotal
        p_impuesto      OUT factura.impuesto%TYPE,                        -- parametro de salida: impuesto
        p_monto_total   OUT factura.monto_total%TYPE                      -- parametro de salida: monto total
    );                                                                    -- fin de los parametros

    -- Lista las facturas de un cliente (une factura con pedido).
    PROCEDURE sp_factura_listar_usuario (                                 -- declara el procedimiento sp_factura_listar_usuario
        p_id_usuario IN  pedido.id_usuario%TYPE,                          -- parametro de entrada: id usuario
        p_cursor     OUT SYS_REFCURSOR                                    -- cursor de salida con el resultado (lo lee quien llama)
    );                                                                    -- fin de los parametros
END pkg_factura;  -- fin de la especificacion
/

CREATE OR REPLACE PACKAGE BODY pkg_factura AS  -- cuerpo del paquete pkg_factura: el codigo de cada procedimiento/funcion

    -- Inserta una factura con los montos indicados y devuelve su id.
    PROCEDURE sp_factura_insertar (                                       -- procedimiento sp_factura_insertar del paquete (recibe parametros)
        p_id_pedido   IN  factura.id_pedido%TYPE,                         -- parametro de entrada: id pedido
        p_subtotal    IN  factura.subtotal%TYPE,                          -- parametro de entrada: subtotal
        p_impuesto    IN  factura.impuesto%TYPE,                          -- parametro de entrada: impuesto
        p_monto_total IN  factura.monto_total%TYPE,                       -- parametro de entrada: monto total
        p_id_factura  OUT factura.id_factura%TYPE                         -- parametro de salida: id factura
    ) IS                                                                  -- fin de los parametros
    BEGIN                                                                 -- inicia la logica del procedimiento
        SELECT seq_factura.NEXTVAL INTO p_id_factura FROM dual;           -- pide el siguiente numero de la secuencia seq_factura (nuevo id) y guarda el resultado en p_id_factura

        INSERT INTO factura (id_factura, id_pedido, subtotal, impuesto, monto_total)  -- inserta un registro en la tabla factura
        VALUES (p_id_factura, p_id_pedido, p_subtotal, p_impuesto, p_monto_total);  -- valores que se guardan

        COMMIT;                                                           -- guarda los cambios de forma permanente
    EXCEPTION                                                             -- si algo falla, el control pasa a este manejador de errores
        WHEN OTHERS THEN                                                  -- si ocurre: cualquier otro error inesperado
            ROLLBACK;                                                     -- deshace los cambios para no dejar datos a medias
            RAISE;                                                        -- vuelve a lanzar el error para que lo vea quien llamo
    END sp_factura_insertar;                                              -- fin del procedimiento

    -- Genera la factura de un pedido: subtotal = monto del pedido, IVA 13% y total.
    PROCEDURE sp_factura_generar (                                        -- procedimiento sp_factura_generar del paquete (recibe parametros)
        p_id_pedido  IN  pedido.id_pedido%TYPE,                           -- parametro de entrada: id pedido
        p_id_factura OUT factura.id_factura%TYPE                          -- parametro de salida: id factura
    ) IS                                                                  -- fin de los parametros
        var_subtotal pedido.monto_total%TYPE;                             -- variable local subtotal (pedido.monto_total%TYPE)
        var_impuesto factura.impuesto%TYPE;                               -- variable local impuesto (factura.impuesto%TYPE)
    BEGIN                                                                 -- inicia la logica del procedimiento
        -- Lee el monto del pedido
        SELECT monto_total INTO var_subtotal                              -- consulta columnas: monto_total y guarda el resultado en var_subtotal
        FROM pedido                                                       -- de la tabla pedido
        WHERE id_pedido = p_id_pedido;                                    -- solo las filas donde id_pedido = p_id_pedido

        var_impuesto := pkg_funciones_usuarios.fn_calcular_iva(var_subtotal);  -- guarda en var_impuesto: pkg_funciones_usuarios.fn_calcular_...

        SELECT seq_factura.NEXTVAL INTO p_id_factura FROM dual;           -- pide el siguiente numero de la secuencia seq_factura (nuevo id) y guarda el resultado en p_id_factura

        INSERT INTO factura (id_factura, id_pedido, subtotal, impuesto, monto_total)  -- inserta un registro en la tabla factura
        VALUES (p_id_factura, p_id_pedido, var_subtotal, var_impuesto, var_subtotal + var_impuesto);  -- valores que se guardan

        COMMIT;                                                           -- guarda los cambios de forma permanente
    EXCEPTION                                                             -- si algo falla, el control pasa a este manejador de errores
        WHEN NO_DATA_FOUND THEN                                           -- si ocurre: el registro buscado no existe
            p_id_factura := NULL;      -- el pedido no existe
        WHEN OTHERS THEN                                                  -- si ocurre: cualquier otro error inesperado
            ROLLBACK;                                                     -- deshace los cambios para no dejar datos a medias
            RAISE;                                                        -- vuelve a lanzar el error para que lo vea quien llamo
    END sp_factura_generar;                                               -- fin del procedimiento

    -- Actualiza los montos de una factura.
    PROCEDURE sp_factura_actualizar (                                     -- procedimiento sp_factura_actualizar del paquete (recibe parametros)
        p_id_factura  IN factura.id_factura%TYPE,                         -- parametro de entrada: id factura
        p_subtotal    IN factura.subtotal%TYPE,                           -- parametro de entrada: subtotal
        p_impuesto    IN factura.impuesto%TYPE,                           -- parametro de entrada: impuesto
        p_monto_total IN factura.monto_total%TYPE                         -- parametro de entrada: monto total
    ) IS                                                                  -- fin de los parametros
    BEGIN                                                                 -- inicia la logica del procedimiento
        UPDATE factura                                                    -- actualiza la tabla factura
        SET subtotal    = p_subtotal,                                     -- nuevo valor de subtotal
            impuesto    = p_impuesto,                                     -- nuevo valor de impuesto
            monto_total = p_monto_total                                   -- nuevo valor de monto_total
        WHERE id_factura = p_id_factura;                                  -- solo las filas donde id_factura = p_id_factura

        COMMIT;                                                           -- guarda los cambios de forma permanente
    EXCEPTION                                                             -- si algo falla, el control pasa a este manejador de errores
        WHEN OTHERS THEN                                                  -- si ocurre: cualquier otro error inesperado
            ROLLBACK;                                                     -- deshace los cambios para no dejar datos a medias
            RAISE;                                                        -- vuelve a lanzar el error para que lo vea quien llamo
    END sp_factura_actualizar;                                            -- fin del procedimiento

    -- Elimina una factura.
    PROCEDURE sp_factura_eliminar (                                       -- procedimiento sp_factura_eliminar del paquete (recibe parametros)
        p_id_factura IN factura.id_factura%TYPE                           -- parametro de entrada: id factura
    ) IS                                                                  -- fin de los parametros
    BEGIN                                                                 -- inicia la logica del procedimiento
        DELETE FROM factura                                               -- borra registros de la tabla factura
        WHERE id_factura = p_id_factura;                                  -- solo las filas donde id_factura = p_id_factura

        COMMIT;                                                           -- guarda los cambios de forma permanente
    EXCEPTION                                                             -- si algo falla, el control pasa a este manejador de errores
        WHEN OTHERS THEN                                                  -- si ocurre: cualquier otro error inesperado
            ROLLBACK;                                                     -- deshace los cambios para no dejar datos a medias
            RAISE;                                                        -- vuelve a lanzar el error para que lo vea quien llamo
    END sp_factura_eliminar;                                              -- fin del procedimiento

    -- Lista todas las facturas.
    PROCEDURE sp_factura_listar (                                         -- procedimiento sp_factura_listar del paquete (recibe parametros)
        p_cursor OUT SYS_REFCURSOR                                        -- cursor de salida con el resultado (lo lee quien llama)
    ) IS                                                                  -- fin de los parametros
    BEGIN                                                                 -- inicia la logica del procedimiento
        OPEN p_cursor FOR                                                 -- abre el cursor de salida con la consulta de abajo
            SELECT id_factura, id_pedido, fecha_emision, subtotal, impuesto, monto_total  -- consulta columnas: id_factura, id_pedido, fecha_emision, subtotal, i...
            FROM factura                                                  -- de la tabla factura
            ORDER BY id_factura;                                          -- ordena por id_factura
    END sp_factura_listar;                                                -- fin del procedimiento

    -- Datos de una factura por id (NULL si no existe).
    PROCEDURE sp_factura_obtener (                                        -- procedimiento sp_factura_obtener del paquete (recibe parametros)
        p_id_factura    IN  factura.id_factura%TYPE,                      -- parametro de entrada: id factura
        p_id_pedido     OUT factura.id_pedido%TYPE,                       -- parametro de salida: id pedido
        p_fecha_emision OUT factura.fecha_emision%TYPE,                   -- parametro de salida: fecha emision
        p_subtotal      OUT factura.subtotal%TYPE,                        -- parametro de salida: subtotal
        p_impuesto      OUT factura.impuesto%TYPE,                        -- parametro de salida: impuesto
        p_monto_total   OUT factura.monto_total%TYPE                      -- parametro de salida: monto total
    ) IS                                                                  -- fin de los parametros
    BEGIN                                                                 -- inicia la logica del procedimiento
        SELECT id_pedido, fecha_emision, subtotal, impuesto, monto_total  -- consulta columnas: id_pedido, fecha_emision, subtotal, impuesto, mon...
        INTO p_id_pedido, p_fecha_emision, p_subtotal, p_impuesto, p_monto_total  -- guarda el resultado en p_id_pedido, p_fecha_emision, p_subto...
        FROM factura                                                      -- de la tabla factura
        WHERE id_factura = p_id_factura;                                  -- solo las filas donde id_factura = p_id_factura
    EXCEPTION                                                             -- si algo falla, el control pasa a este manejador de errores
        WHEN NO_DATA_FOUND THEN                                           -- si ocurre: el registro buscado no existe
            p_id_pedido     := NULL;                                      -- guarda en p_id_pedido: NULL
            p_fecha_emision := NULL;                                      -- guarda en p_fecha_emision: NULL
            p_subtotal      := NULL;                                      -- guarda en p_subtotal: NULL
            p_impuesto      := NULL;                                      -- guarda en p_impuesto: NULL
            p_monto_total   := NULL;                                      -- guarda en p_monto_total: NULL
    END sp_factura_obtener;                                               -- fin del procedimiento

    -- Lista las facturas de un cliente (une factura con pedido).
    PROCEDURE sp_factura_listar_usuario (                                 -- procedimiento sp_factura_listar_usuario del paquete (recibe parametros)
        p_id_usuario IN  pedido.id_usuario%TYPE,                          -- parametro de entrada: id usuario
        p_cursor     OUT SYS_REFCURSOR                                    -- cursor de salida con el resultado (lo lee quien llama)
    ) IS                                                                  -- fin de los parametros
    BEGIN                                                                 -- inicia la logica del procedimiento
        OPEN p_cursor FOR                                                 -- abre el cursor de salida con la consulta de abajo
            SELECT f.id_factura, f.id_pedido, f.fecha_emision,            -- consulta columnas: id_factura, id_pedido, fecha_emision
                   f.subtotal, f.impuesto, f.monto_total                  -- columnas: subtotal, impuesto, monto_total
            FROM factura f                                                -- de la tabla factura (alias f)
            INNER JOIN pedido p ON p.id_pedido = f.id_pedido              -- une con la tabla pedido para traer sus datos
            WHERE p.id_usuario = p_id_usuario                             -- solo las filas donde p.id_usuario = p_id_usuario
            ORDER BY f.fecha_emision DESC;                                -- ordena por f.fecha_emision DESC
    END sp_factura_listar_usuario;                                        -- fin del procedimiento
END pkg_factura;  -- fin del cuerpo del paquete
/

-- ----------------------------------------------------------------------------------------------------
-- PAQUETE PKG_MENSAJE_CONTACTO: CRUD de la tabla mensaje_contacto
-- ----------------------------------------------------------------------------------------------------
CREATE OR REPLACE PACKAGE pkg_mensaje_contacto AS  -- especificacion del paquete pkg_mensaje_contacto: lo que se puede llamar desde afuera

    -- Guarda un mensaje del formulario de contacto y devuelve su id.
    PROCEDURE sp_mensaje_insertar (                                       -- declara el procedimiento sp_mensaje_insertar
        p_nombre_remitente IN  mensaje_contacto.nombre_remitente%TYPE,    -- parametro de entrada: nombre remitente
        p_correo_remitente IN  mensaje_contacto.correo_remitente%TYPE,    -- parametro de entrada: correo remitente
        p_asunto           IN  mensaje_contacto.asunto%TYPE,              -- parametro de entrada: asunto
        p_mensaje          IN  mensaje_contacto.mensaje%TYPE,             -- parametro de entrada: mensaje
        p_id_mensaje       OUT mensaje_contacto.id_mensaje%TYPE           -- parametro de salida: id mensaje
    );                                                                    -- fin de los parametros

    -- Corrige los datos de un mensaje.
    PROCEDURE sp_mensaje_actualizar (                                     -- declara el procedimiento sp_mensaje_actualizar
        p_id_mensaje       IN mensaje_contacto.id_mensaje%TYPE,           -- parametro de entrada: id mensaje
        p_nombre_remitente IN mensaje_contacto.nombre_remitente%TYPE,     -- parametro de entrada: nombre remitente
        p_correo_remitente IN mensaje_contacto.correo_remitente%TYPE,     -- parametro de entrada: correo remitente
        p_asunto           IN mensaje_contacto.asunto%TYPE,               -- parametro de entrada: asunto
        p_mensaje          IN mensaje_contacto.mensaje%TYPE               -- parametro de entrada: mensaje
    );                                                                    -- fin de los parametros

    -- Elimina un mensaje.
    PROCEDURE sp_mensaje_eliminar (                                       -- declara el procedimiento sp_mensaje_eliminar
        p_id_mensaje IN mensaje_contacto.id_mensaje%TYPE                  -- parametro de entrada: id mensaje
    );                                                                    -- fin de los parametros

    -- Lista los mensajes, del mas reciente al mas antiguo.
    PROCEDURE sp_mensaje_listar (                                         -- declara el procedimiento sp_mensaje_listar
        p_cursor OUT SYS_REFCURSOR                                        -- cursor de salida con el resultado (lo lee quien llama)
    );                                                                    -- fin de los parametros

    -- Datos de un mensaje por id ('N/A' y NULL si no existe).
    PROCEDURE sp_mensaje_obtener (                                        -- declara el procedimiento sp_mensaje_obtener
        p_id_mensaje       IN  mensaje_contacto.id_mensaje%TYPE,          -- parametro de entrada: id mensaje
        p_nombre_remitente OUT mensaje_contacto.nombre_remitente%TYPE,    -- parametro de salida: nombre remitente
        p_correo_remitente OUT mensaje_contacto.correo_remitente%TYPE,    -- parametro de salida: correo remitente
        p_asunto           OUT mensaje_contacto.asunto%TYPE,              -- parametro de salida: asunto
        p_mensaje          OUT mensaje_contacto.mensaje%TYPE,             -- parametro de salida: mensaje
        p_fecha_envio      OUT mensaje_contacto.fecha_envio%TYPE          -- parametro de salida: fecha envio
    );                                                                    -- fin de los parametros
END pkg_mensaje_contacto;  -- fin de la especificacion
/

CREATE OR REPLACE PACKAGE BODY pkg_mensaje_contacto AS  -- cuerpo del paquete pkg_mensaje_contacto: el codigo de cada procedimiento/funcion

    -- Guarda un mensaje del formulario de contacto y devuelve su id.
    PROCEDURE sp_mensaje_insertar (                                       -- procedimiento sp_mensaje_insertar del paquete (recibe parametros)
        p_nombre_remitente IN  mensaje_contacto.nombre_remitente%TYPE,    -- parametro de entrada: nombre remitente
        p_correo_remitente IN  mensaje_contacto.correo_remitente%TYPE,    -- parametro de entrada: correo remitente
        p_asunto           IN  mensaje_contacto.asunto%TYPE,              -- parametro de entrada: asunto
        p_mensaje          IN  mensaje_contacto.mensaje%TYPE,             -- parametro de entrada: mensaje
        p_id_mensaje       OUT mensaje_contacto.id_mensaje%TYPE           -- parametro de salida: id mensaje
    ) IS                                                                  -- fin de los parametros
    BEGIN                                                                 -- inicia la logica del procedimiento
        SELECT seq_mensaje_contacto.NEXTVAL INTO p_id_mensaje FROM dual;  -- pide el siguiente numero de la secuencia seq_mensaje_contacto (nuevo id) y guarda el resultado en p_id_mensaje

        INSERT INTO mensaje_contacto                                      -- inserta un registro en la tabla mensaje_contacto
            (id_mensaje, nombre_remitente, correo_remitente, asunto, mensaje)  -- columnas que se llenan
        VALUES                                                            -- valores que se guardan
            (p_id_mensaje, p_nombre_remitente, p_correo_remitente, p_asunto, p_mensaje);  -- resto de los valores que se guardan

        COMMIT;                                                           -- guarda los cambios de forma permanente
    EXCEPTION                                                             -- si algo falla, el control pasa a este manejador de errores
        WHEN OTHERS THEN                                                  -- si ocurre: cualquier otro error inesperado
            ROLLBACK;                                                     -- deshace los cambios para no dejar datos a medias
            RAISE;                                                        -- vuelve a lanzar el error para que lo vea quien llamo
    END sp_mensaje_insertar;                                              -- fin del procedimiento

    -- Corrige los datos de un mensaje.
    PROCEDURE sp_mensaje_actualizar (                                     -- procedimiento sp_mensaje_actualizar del paquete (recibe parametros)
        p_id_mensaje       IN mensaje_contacto.id_mensaje%TYPE,           -- parametro de entrada: id mensaje
        p_nombre_remitente IN mensaje_contacto.nombre_remitente%TYPE,     -- parametro de entrada: nombre remitente
        p_correo_remitente IN mensaje_contacto.correo_remitente%TYPE,     -- parametro de entrada: correo remitente
        p_asunto           IN mensaje_contacto.asunto%TYPE,               -- parametro de entrada: asunto
        p_mensaje          IN mensaje_contacto.mensaje%TYPE               -- parametro de entrada: mensaje
    ) IS                                                                  -- fin de los parametros
    BEGIN                                                                 -- inicia la logica del procedimiento
        UPDATE mensaje_contacto                                           -- actualiza la tabla mensaje_contacto
        SET nombre_remitente = p_nombre_remitente,                        -- nuevo valor de nombre_remitente
            correo_remitente = p_correo_remitente,                        -- nuevo valor de correo_remitente
            asunto           = p_asunto,                                  -- nuevo valor de asunto
            mensaje          = p_mensaje                                  -- nuevo valor de mensaje
        WHERE id_mensaje = p_id_mensaje;                                  -- solo las filas donde id_mensaje = p_id_mensaje

        COMMIT;                                                           -- guarda los cambios de forma permanente
    EXCEPTION                                                             -- si algo falla, el control pasa a este manejador de errores
        WHEN OTHERS THEN                                                  -- si ocurre: cualquier otro error inesperado
            ROLLBACK;                                                     -- deshace los cambios para no dejar datos a medias
            RAISE;                                                        -- vuelve a lanzar el error para que lo vea quien llamo
    END sp_mensaje_actualizar;                                            -- fin del procedimiento

    -- Elimina un mensaje.
    PROCEDURE sp_mensaje_eliminar (                                       -- procedimiento sp_mensaje_eliminar del paquete (recibe parametros)
        p_id_mensaje IN mensaje_contacto.id_mensaje%TYPE                  -- parametro de entrada: id mensaje
    ) IS                                                                  -- fin de los parametros
    BEGIN                                                                 -- inicia la logica del procedimiento
        DELETE FROM mensaje_contacto                                      -- borra registros de la tabla mensaje_contacto
        WHERE id_mensaje = p_id_mensaje;                                  -- solo las filas donde id_mensaje = p_id_mensaje

        COMMIT;                                                           -- guarda los cambios de forma permanente
    EXCEPTION                                                             -- si algo falla, el control pasa a este manejador de errores
        WHEN OTHERS THEN                                                  -- si ocurre: cualquier otro error inesperado
            ROLLBACK;                                                     -- deshace los cambios para no dejar datos a medias
            RAISE;                                                        -- vuelve a lanzar el error para que lo vea quien llamo
    END sp_mensaje_eliminar;                                              -- fin del procedimiento

    -- Lista los mensajes, del mas reciente al mas antiguo.
    PROCEDURE sp_mensaje_listar (                                         -- procedimiento sp_mensaje_listar del paquete (recibe parametros)
        p_cursor OUT SYS_REFCURSOR                                        -- cursor de salida con el resultado (lo lee quien llama)
    ) IS                                                                  -- fin de los parametros
    BEGIN                                                                 -- inicia la logica del procedimiento
        OPEN p_cursor FOR                                                 -- abre el cursor de salida con la consulta de abajo
            SELECT id_mensaje, nombre_remitente, correo_remitente,        -- consulta columnas: id_mensaje, nombre_remitente, correo_remitente
                   asunto, mensaje, fecha_envio                           -- columnas: asunto, mensaje, fecha_envio
            FROM mensaje_contacto                                         -- de la tabla mensaje_contacto
            ORDER BY fecha_envio DESC;                                    -- ordena por fecha_envio DESC
    END sp_mensaje_listar;                                                -- fin del procedimiento

    -- Datos de un mensaje por id ('N/A' y NULL si no existe).
    PROCEDURE sp_mensaje_obtener (                                        -- procedimiento sp_mensaje_obtener del paquete (recibe parametros)
        p_id_mensaje       IN  mensaje_contacto.id_mensaje%TYPE,          -- parametro de entrada: id mensaje
        p_nombre_remitente OUT mensaje_contacto.nombre_remitente%TYPE,    -- parametro de salida: nombre remitente
        p_correo_remitente OUT mensaje_contacto.correo_remitente%TYPE,    -- parametro de salida: correo remitente
        p_asunto           OUT mensaje_contacto.asunto%TYPE,              -- parametro de salida: asunto
        p_mensaje          OUT mensaje_contacto.mensaje%TYPE,             -- parametro de salida: mensaje
        p_fecha_envio      OUT mensaje_contacto.fecha_envio%TYPE          -- parametro de salida: fecha envio
    ) IS                                                                  -- fin de los parametros
    BEGIN                                                                 -- inicia la logica del procedimiento
        SELECT nombre_remitente, correo_remitente, asunto, mensaje, fecha_envio  -- consulta columnas: nombre_remitente, correo_remitente, asunto, mensa...
        INTO p_nombre_remitente, p_correo_remitente, p_asunto, p_mensaje, p_fecha_envio  -- guarda el resultado en p_nombre_remitente, p_correo_remitent...
        FROM mensaje_contacto                                             -- de la tabla mensaje_contacto
        WHERE id_mensaje = p_id_mensaje;                                  -- solo las filas donde id_mensaje = p_id_mensaje
    EXCEPTION                                                             -- si algo falla, el control pasa a este manejador de errores
        WHEN NO_DATA_FOUND THEN                                           -- si ocurre: el registro buscado no existe
            p_nombre_remitente := 'N/A';                                  -- guarda en p_nombre_remitente: 'N/A'
            p_correo_remitente := 'N/A';                                  -- guarda en p_correo_remitente: 'N/A'
            p_asunto           := 'N/A';                                  -- guarda en p_asunto: 'N/A'
            p_mensaje          := 'N/A';                                  -- guarda en p_mensaje: 'N/A'
            p_fecha_envio      := NULL;                                   -- guarda en p_fecha_envio: NULL
    END sp_mensaje_obtener;                                               -- fin del procedimiento
END pkg_mensaje_contacto;  -- fin del cuerpo del paquete
/

-- ----------------------------------------------------------------------------------------------------
-- PAQUETE PKG_REPORTES_USUARIOS: Reportes con cursor del modulo usuarios
-- ----------------------------------------------------------------------------------------------------
CREATE OR REPLACE PACKAGE pkg_reportes_usuarios AS  -- especificacion del paquete pkg_reportes_usuarios: lo que se puede llamar desde afuera

    -- Reporte con cursor implicito (FOR): cada usuario con su rol.
    PROCEDURE sp_reporte_usuarios_roles;                                  -- declara el procedimiento sp_reporte_usuarios_roles

    -- Reporte con cursor explicito: usuarios sin direccion de envio.
    PROCEDURE sp_reporte_usuarios_sin_dir;                                -- declara el procedimiento sp_reporte_usuarios_sin_dir

    -- Reporte con cursor explicito: total facturado por cliente (GROUP BY y SUM).
    PROCEDURE sp_reporte_total_facturado;                                 -- declara el procedimiento sp_reporte_total_facturado
END pkg_reportes_usuarios;  -- fin de la especificacion
/

CREATE OR REPLACE PACKAGE BODY pkg_reportes_usuarios AS  -- cuerpo del paquete pkg_reportes_usuarios: el codigo de cada procedimiento/funcion

    -- Reporte con cursor implicito (FOR): cada usuario con su rol.
    PROCEDURE sp_reporte_usuarios_roles IS                                -- procedimiento sp_reporte_usuarios_roles del paquete
    BEGIN                                                                 -- inicia la logica del procedimiento
        FOR X IN (SELECT u.nombre, u.correo, r.nombre_rol                 -- cursor implicito: recorre fila por fila el resultado de la consulta (X es la fila actual)
                  FROM usuario u                                          -- de la tabla usuario (alias u)
                  INNER JOIN usuario_rol ur ON ur.id_usuario = u.id_usuario  -- une con la tabla usuario_rol para traer sus datos
                  INNER JOIN rol r          ON r.id_rol      = ur.id_rol  -- une con la tabla rol para traer sus datos
                  ORDER BY u.nombre) LOOP                                 -- ordena por u.nombre) LOOP
            DBMS_OUTPUT.PUT_LINE(X.nombre || ' (' || X.correo || ') - Rol: ' || X.nombre_rol);  -- imprime el resultado en pantalla
        END LOOP;                                                         -- fin del ciclo
    END sp_reporte_usuarios_roles;                                        -- fin del procedimiento

    -- Reporte con cursor explicito: usuarios sin direccion de envio.
    PROCEDURE sp_reporte_usuarios_sin_dir IS                              -- procedimiento sp_reporte_usuarios_sin_dir del paquete
        -- Cursor explicito: define la consulta que se va a recorrer
        CURSOR c_sin_direccion IS                                         -- cursor explicito c_sin_direccion: recorre las filas de la consulta de abajo
            SELECT u.id_usuario, u.nombre, u.correo                       -- consulta columnas: id_usuario, nombre, correo
            FROM usuario u                                                -- de la tabla usuario (alias u)
            WHERE NOT EXISTS (SELECT 1                                    -- solo las filas donde NOT EXISTS (SELECT 1
                              FROM direccion_envio d                      -- de la tabla direccion_envio (alias d)
                              WHERE d.id_usuario = u.id_usuario);         -- solo las filas donde d.id_usuario = u.id_usuario)

        -- Variables con el mismo tipo de las columnas (%TYPE)
        var_id     usuario.id_usuario%TYPE;                               -- variable local id (usuario.id_usuario%TYPE)
        var_nombre usuario.nombre%TYPE;                                   -- variable local nombre (usuario.nombre%TYPE)
        var_correo usuario.correo%TYPE;                                   -- variable local correo (usuario.correo%TYPE)
    BEGIN                                                                 -- inicia la logica del procedimiento
        OPEN c_sin_direccion;                                   -- abre el cursor
        LOOP                                                              -- inicio del ciclo
            FETCH c_sin_direccion INTO var_id, var_nombre, var_correo;   -- lee una fila
            EXIT WHEN c_sin_direccion%NOTFOUND;                 -- sale cuando ya no hay mas filas
            DBMS_OUTPUT.PUT_LINE('Sin direccion: ' || var_id || ' - ' || var_nombre || ' (' || var_correo || ')');  -- imprime el resultado en pantalla
        END LOOP;                                                         -- fin del ciclo
        CLOSE c_sin_direccion;                                  -- cierra el cursor
    END sp_reporte_usuarios_sin_dir;                                      -- fin del procedimiento

    -- Reporte con cursor explicito: total facturado por cliente (GROUP BY y SUM).
    PROCEDURE sp_reporte_total_facturado IS                               -- procedimiento sp_reporte_total_facturado del paquete
        CURSOR c_facturado IS                                             -- cursor explicito c_facturado: recorre las filas de la consulta de abajo
            SELECT u.nombre,                                              -- consulta columnas: nombre
                   COUNT(f.id_factura) AS cantidad_facturas,              -- cuenta los registros (cantidad_facturas)
                   SUM(f.monto_total)  AS total_facturado                 -- suma los valores (total_facturado)
            FROM usuario u                                                -- de la tabla usuario (alias u)
            INNER JOIN pedido p  ON p.id_usuario = u.id_usuario           -- une con la tabla pedido para traer sus datos
            INNER JOIN factura f ON f.id_pedido  = p.id_pedido            -- une con la tabla factura para traer sus datos
            GROUP BY u.nombre                                             -- agrupa por u.nombre
            ORDER BY total_facturado DESC;                                -- ordena por total_facturado DESC

        var_nombre   usuario.nombre%TYPE;                                 -- variable local nombre (usuario.nombre%TYPE)
        var_cantidad NUMBER;                                              -- variable local cantidad (NUMBER)
        var_total    NUMBER;                                              -- variable local total (NUMBER)
    BEGIN                                                                 -- inicia la logica del procedimiento
        OPEN c_facturado;                                                 -- abre el cursor c_facturado
        LOOP                                                              -- inicio del ciclo
            FETCH c_facturado INTO var_nombre, var_cantidad, var_total;   -- lee una fila del cursor c_facturado
            EXIT WHEN c_facturado%NOTFOUND;                               -- sale del ciclo cuando ya no hay mas filas
            DBMS_OUTPUT.PUT_LINE(var_nombre || ': ' || var_cantidad || ' factura(s), total ' || var_total);  -- imprime el resultado en pantalla
        END LOOP;                                                         -- fin del ciclo
        CLOSE c_facturado;                                                -- cierra el cursor c_facturado
    END sp_reporte_total_facturado;                                       -- fin del procedimiento
END pkg_reportes_usuarios;  -- fin del cuerpo del paquete
/

-- ----------------------------------------------------------------------------------------------------
-- PAQUETE PKG_CATEGORIA: CRUD de la tabla categoria
-- ----------------------------------------------------------------------------------------------------
CREATE OR REPLACE PACKAGE pkg_categoria AS  -- especificacion del paquete pkg_categoria: lo que se puede llamar desde afuera

    -- Inserta una categoria nueva y devuelve su id.
    PROCEDURE sp_insertar_categoria (                                     -- declara el procedimiento sp_insertar_categoria
        p_nombre       IN  VARCHAR2,                                      -- parametro de entrada: nombre
        p_descripcion  IN  VARCHAR2,                                      -- parametro de entrada: descripcion
        p_id_categoria OUT NUMBER                                         -- parametro de salida: id categoria
    );                                                                    -- fin de los parametros

    -- Devuelve una categoria por id ('N/A' y NULL si no existe).
    PROCEDURE sp_obtener_categoria (                                      -- declara el procedimiento sp_obtener_categoria
        p_id_categoria IN  categoria.id_categoria%TYPE,                   -- parametro de entrada: id categoria
        p_nombre       OUT categoria.nombre_categoria%TYPE,               -- parametro de salida: nombre
        p_descripcion  OUT categoria.descripcion%TYPE                     -- parametro de salida: descripcion
    );                                                                    -- fin de los parametros

    -- Actualiza el nombre y la descripcion de una categoria.
    PROCEDURE sp_actualizar_categoria (                                   -- declara el procedimiento sp_actualizar_categoria
        p_id_categoria IN NUMBER,                                         -- parametro de entrada: id categoria
        p_nombre       IN VARCHAR2,                                       -- parametro de entrada: nombre
        p_descripcion  IN VARCHAR2                                        -- parametro de entrada: descripcion
    );                                                                    -- fin de los parametros

    -- Elimina una categoria si no tiene productos (ORA-02292).
    PROCEDURE sp_eliminar_categoria (                                     -- declara el procedimiento sp_eliminar_categoria
        p_id_categoria IN NUMBER                                          -- parametro de entrada: id categoria
    );                                                                    -- fin de los parametros

    -- Lista las categorias (SYS_REFCURSOR).
    PROCEDURE sp_listar_categorias (                                      -- declara el procedimiento sp_listar_categorias
        p_cursor OUT SYS_REFCURSOR                                        -- cursor de salida con el resultado (lo lee quien llama)
    );                                                                    -- fin de los parametros
END pkg_categoria;  -- fin de la especificacion
/

CREATE OR REPLACE PACKAGE BODY pkg_categoria AS  -- cuerpo del paquete pkg_categoria: el codigo de cada procedimiento/funcion

    -- Inserta una categoria nueva y devuelve su id.
    PROCEDURE sp_insertar_categoria (                                     -- procedimiento sp_insertar_categoria del paquete (recibe parametros)
        p_nombre       IN  VARCHAR2,                                      -- parametro de entrada: nombre
        p_descripcion  IN  VARCHAR2,                                      -- parametro de entrada: descripcion
        p_id_categoria OUT NUMBER                                         -- parametro de salida: id categoria
    )                                                                     -- fin de los parametros
    AS                                                                    -- empieza la zona de declaraciones
        e_invalido EXCEPTION; -- Excepcion personalizada para parametros nulos o vacios
    BEGIN                                                                 -- inicia la logica del procedimiento
        IF p_nombre IS NULL OR TRIM(p_nombre) IS NULL THEN                -- si falta algun dato obligatorio
            RAISE e_invalido;                                             -- salta al manejador de e_invalido (parametros invalidos)
        END IF;                                                           -- fin del IF

        SELECT seq_categoria.NEXTVAL INTO p_id_categoria FROM dual; -- Genera el siguiente ID con la secuencia de la tabla

        INSERT INTO categoria (id_categoria, nombre_categoria, descripcion)  -- columnas: INSERT INTO categoria (id_categoria, nombre_categ...
        VALUES (p_id_categoria, TRIM(p_nombre), p_descripcion);           -- columnas: VALUES (p_id_categoria, TRIM(p_nombre), p_descrip...

        COMMIT; -- Confirma la transaccion en Oracle Cloud
    EXCEPTION                                                             -- si algo falla, el control pasa a este manejador de errores
        WHEN e_invalido THEN                                              -- si ocurre: parametros invalidos
            ROLLBACK;                                                     -- deshace los cambios para no dejar datos a medias
            RAISE_APPLICATION_ERROR(-20005, 'sp_insertar_categoria: el nombre es obligatorio.');  -- informa el error -20005: parametros invalidos
        -- DUP_VAL_ON_INDEX: Se activa si se viola la restriccion UNIQUE de nombre_categoria o la PK.
        WHEN DUP_VAL_ON_INDEX THEN                                        -- si ocurre: ya existe un registro con ese valor unico
            ROLLBACK;                                                     -- deshace los cambios para no dejar datos a medias
            RAISE_APPLICATION_ERROR(-20001, 'sp_insertar_categoria: ya existe una categoria con ese nombre.');  -- informa el error -20001: duplicado: ya existe un registro con ese valor
        WHEN OTHERS THEN                                                  -- si ocurre: cualquier otro error inesperado
            ROLLBACK;                                                     -- deshace los cambios para no dejar datos a medias
            RAISE_APPLICATION_ERROR(-20999, 'sp_insertar_categoria: ' || SQLERRM);  -- informa el error -20999: error inesperado
    END sp_insertar_categoria;                                            -- fin del procedimiento

    -- Devuelve una categoria por id ('N/A' y NULL si no existe).
    PROCEDURE sp_obtener_categoria (                                      -- procedimiento sp_obtener_categoria del paquete (recibe parametros)
        p_id_categoria IN  categoria.id_categoria%TYPE,                   -- parametro de entrada: id categoria
        p_nombre       OUT categoria.nombre_categoria%TYPE,               -- parametro de salida: nombre
        p_descripcion  OUT categoria.descripcion%TYPE                     -- parametro de salida: descripcion
    )                                                                     -- fin de los parametros
    AS                                                                    -- empieza la zona de declaraciones
    BEGIN                                                                 -- inicia la logica del procedimiento
        SELECT nombre_categoria, descripcion                              -- consulta columnas: nombre_categoria, descripcion
          INTO p_nombre, p_descripcion                                    -- guarda el resultado en p_nombre, p_descripcion
          FROM categoria                                                  -- de la tabla categoria
         WHERE id_categoria = p_id_categoria;                             -- solo las filas donde id_categoria = p_id_categoria
    EXCEPTION                                                             -- si algo falla, el control pasa a este manejador de errores
        WHEN NO_DATA_FOUND THEN                                           -- si ocurre: el registro buscado no existe
            p_nombre      := 'N/A';                                       -- guarda en p_nombre: 'N/A'
            p_descripcion := NULL;                                        -- guarda en p_descripcion: NULL
        WHEN OTHERS THEN                                                  -- si ocurre: cualquier otro error inesperado
            RAISE_APPLICATION_ERROR(-20999, 'sp_obtener_categoria: ' || SQLERRM);  -- informa el error -20999: error inesperado
    END sp_obtener_categoria;                                             -- fin del procedimiento

    -- Actualiza el nombre y la descripcion de una categoria.
    PROCEDURE sp_actualizar_categoria (                                   -- procedimiento sp_actualizar_categoria del paquete (recibe parametros)
        p_id_categoria IN NUMBER,                                         -- parametro de entrada: id categoria
        p_nombre       IN VARCHAR2,                                       -- parametro de entrada: nombre
        p_descripcion  IN VARCHAR2                                        -- parametro de entrada: descripcion
    )                                                                     -- fin de los parametros
    AS                                                                    -- empieza la zona de declaraciones
        e_invalido EXCEPTION;                                             -- excepcion propia para parametros invalidos
    BEGIN                                                                 -- inicia la logica del procedimiento
        IF p_id_categoria IS NULL OR p_nombre IS NULL OR TRIM(p_nombre) IS NULL THEN  -- si falta algun dato obligatorio
            RAISE e_invalido;                                             -- salta al manejador de e_invalido (parametros invalidos)
        END IF;                                                           -- fin del IF

        UPDATE categoria                                                  -- actualiza la tabla categoria
           SET nombre_categoria = TRIM(p_nombre),                         -- nuevo valor de nombre_categoria
               descripcion      = p_descripcion                           -- nuevo valor de descripcion
         WHERE id_categoria = p_id_categoria;                             -- solo las filas donde id_categoria = p_id_categoria

        -- SQL%ROWCOUNT = 0 indica que el ID enviado desde Java no existia en la tabla
        IF SQL%ROWCOUNT = 0 THEN                                          -- si no se afecto ninguna fila, el id enviado no existe
            RAISE NO_DATA_FOUND;                                          -- fuerza el error "no existe" para que lo atienda el EXCEPTION
        END IF;                                                           -- fin del IF

        COMMIT;                                                           -- guarda los cambios de forma permanente
    EXCEPTION                                                             -- si algo falla, el control pasa a este manejador de errores
        WHEN e_invalido THEN                                              -- si ocurre: parametros invalidos
            ROLLBACK;                                                     -- deshace los cambios para no dejar datos a medias
            RAISE_APPLICATION_ERROR(-20005, 'sp_actualizar_categoria: parametros invalidos.');  -- informa el error -20005: parametros invalidos
        WHEN DUP_VAL_ON_INDEX THEN                                        -- si ocurre: ya existe un registro con ese valor unico
            ROLLBACK;                                                     -- deshace los cambios para no dejar datos a medias
            RAISE_APPLICATION_ERROR(-20001, 'sp_actualizar_categoria: el nombre ya esta en uso.');  -- informa el error -20001: duplicado: ya existe un registro con ese valor
        WHEN NO_DATA_FOUND THEN                                           -- si ocurre: el registro buscado no existe
            ROLLBACK;                                                     -- deshace los cambios para no dejar datos a medias
            RAISE_APPLICATION_ERROR(-20002, 'sp_actualizar_categoria: la categoria no existe.');  -- informa el error -20002: el registro no existe
        WHEN OTHERS THEN                                                  -- si ocurre: cualquier otro error inesperado
            ROLLBACK;                                                     -- deshace los cambios para no dejar datos a medias
            RAISE_APPLICATION_ERROR(-20999, 'sp_actualizar_categoria: ' || SQLERRM);  -- informa el error -20999: error inesperado
    END sp_actualizar_categoria;                                          -- fin del procedimiento

    -- Elimina una categoria si no tiene productos (ORA-02292).
    PROCEDURE sp_eliminar_categoria (                                     -- procedimiento sp_eliminar_categoria del paquete (recibe parametros)
        p_id_categoria IN NUMBER                                          -- parametro de entrada: id categoria
    )                                                                     -- fin de los parametros
    AS                                                                    -- empieza la zona de declaraciones
        e_hijos EXCEPTION;                                                -- excepcion propia para registros hijos asociados
        -- Asocia el error nativo de Oracle ORA-02292 (registros hijos encontrados) a e_hijos
        PRAGMA EXCEPTION_INIT(e_hijos, -2292);                            -- liga ORA-02292 (existen registros hijos) con e_hijos
    BEGIN                                                                 -- inicia la logica del procedimiento
        DELETE FROM categoria WHERE id_categoria = p_id_categoria;        -- borra de la tabla categoria solo la fila indicada

        IF SQL%ROWCOUNT = 0 THEN                                          -- si no se afecto ninguna fila, el id enviado no existe
            RAISE NO_DATA_FOUND;                                          -- fuerza el error "no existe" para que lo atienda el EXCEPTION
        END IF;                                                           -- fin del IF

        COMMIT;                                                           -- guarda los cambios de forma permanente
    EXCEPTION                                                             -- si algo falla, el control pasa a este manejador de errores
        -- Impide borrar la categoria si ya tiene productos asignados
        WHEN e_hijos THEN                                                 -- si ocurre: registros hijos asociados
            ROLLBACK;                                                     -- deshace los cambios para no dejar datos a medias
            RAISE_APPLICATION_ERROR(-20003, 'sp_eliminar_categoria: la categoria tiene productos asociados.');  -- informa el error -20003: tiene registros dependientes (hijos)
        WHEN NO_DATA_FOUND THEN                                           -- si ocurre: el registro buscado no existe
            ROLLBACK;                                                     -- deshace los cambios para no dejar datos a medias
            RAISE_APPLICATION_ERROR(-20002, 'sp_eliminar_categoria: la categoria no existe.');  -- informa el error -20002: el registro no existe
        WHEN OTHERS THEN                                                  -- si ocurre: cualquier otro error inesperado
            ROLLBACK;                                                     -- deshace los cambios para no dejar datos a medias
            RAISE_APPLICATION_ERROR(-20999, 'sp_eliminar_categoria: ' || SQLERRM);  -- informa el error -20999: error inesperado
    END sp_eliminar_categoria;                                            -- fin del procedimiento

    -- Lista las categorias (SYS_REFCURSOR).
    PROCEDURE sp_listar_categorias (                                      -- procedimiento sp_listar_categorias del paquete (recibe parametros)
        p_cursor OUT SYS_REFCURSOR                                        -- cursor de salida con el resultado (lo lee quien llama)
    )                                                                     -- fin de los parametros
    AS                                                                    -- empieza la zona de declaraciones
    BEGIN                                                                 -- inicia la logica del procedimiento
        OPEN p_cursor FOR                                                 -- abre el cursor de salida con la consulta de abajo
        SELECT id_categoria, nombre_categoria, descripcion                -- consulta columnas: id_categoria, nombre_categoria, descripcion
          FROM categoria                                                  -- de la tabla categoria
         ORDER BY id_categoria;                                           -- ordena por id_categoria
    END sp_listar_categorias;                                             -- fin del procedimiento
END pkg_categoria;  -- fin del cuerpo del paquete
/

-- ----------------------------------------------------------------------------------------------------
-- PAQUETE PKG_PRODUCTO: CRUD de la tabla producto
-- ----------------------------------------------------------------------------------------------------
CREATE OR REPLACE PACKAGE pkg_producto AS  -- especificacion del paquete pkg_producto: lo que se puede llamar desde afuera

    -- Inserta un producto en una categoria existente y devuelve su id.
    PROCEDURE sp_insertar_producto (                                      -- declara el procedimiento sp_insertar_producto
        p_id_categoria    IN  NUMBER,                                     -- parametro de entrada: id categoria
        p_nombre_producto IN  VARCHAR2,                                   -- parametro de entrada: nombre producto
        p_descripcion     IN  VARCHAR2,                                   -- parametro de entrada: descripcion
        p_precio_base     IN  NUMBER,                                     -- parametro de entrada: precio base
        p_imagen_url      IN  VARCHAR2,                                   -- parametro de entrada: imagen url
        p_id_producto     OUT NUMBER                                      -- parametro de salida: id producto
    );                                                                    -- fin de los parametros

    -- Devuelve un producto por id para el detalle ('N/A' y NULL si no existe).
    PROCEDURE sp_obtener_producto (                                       -- declara el procedimiento sp_obtener_producto
        p_id_producto      IN  producto.id_producto%TYPE,                 -- parametro de entrada: id producto
        p_id_categoria     OUT producto.id_categoria%TYPE,                -- parametro de salida: id categoria
        p_nombre_producto  OUT producto.nombre_producto%TYPE,             -- parametro de salida: nombre producto
        p_descripcion      OUT producto.descripcion%TYPE,                 -- parametro de salida: descripcion
        p_precio_base      OUT producto.precio_base%TYPE,                 -- parametro de salida: precio base
        p_imagen_url       OUT producto.imagen_url%TYPE,                  -- parametro de salida: imagen url
        p_nombre_categoria OUT categoria.nombre_categoria%TYPE            -- parametro de salida: nombre categoria
    );                                                                    -- fin de los parametros

    -- Actualiza los datos de un producto.
    PROCEDURE sp_actualizar_producto (                                    -- declara el procedimiento sp_actualizar_producto
        p_id_producto     IN NUMBER,                                      -- parametro de entrada: id producto
        p_id_categoria    IN NUMBER,                                      -- parametro de entrada: id categoria
        p_nombre_producto IN VARCHAR2,                                    -- parametro de entrada: nombre producto
        p_descripcion     IN VARCHAR2,                                    -- parametro de entrada: descripcion
        p_precio_base     IN NUMBER,                                      -- parametro de entrada: precio base
        p_imagen_url      IN VARCHAR2                                     -- parametro de entrada: imagen url
    );                                                                    -- fin de los parametros

    -- Elimina un producto si no tiene variantes ni pedidos (ORA-02292).
    PROCEDURE sp_eliminar_producto (                                      -- declara el procedimiento sp_eliminar_producto
        p_id_producto IN NUMBER                                           -- parametro de entrada: id producto
    );                                                                    -- fin de los parametros

    -- Lista los productos con su categoria (SYS_REFCURSOR).
    PROCEDURE sp_listar_productos (                                       -- declara el procedimiento sp_listar_productos
        p_cursor OUT SYS_REFCURSOR                                        -- cursor de salida con el resultado (lo lee quien llama)
    );                                                                    -- fin de los parametros

    -- Lista los productos de una categoria.
    PROCEDURE sp_listar_productos_categoria (                             -- declara el procedimiento sp_listar_productos_categoria
        p_id_categoria IN  producto.id_categoria%TYPE,                    -- parametro de entrada: id categoria
        p_cursor       OUT SYS_REFCURSOR                                  -- cursor de salida con el resultado (lo lee quien llama)
    );                                                                    -- fin de los parametros
END pkg_producto;  -- fin de la especificacion
/

CREATE OR REPLACE PACKAGE BODY pkg_producto AS  -- cuerpo del paquete pkg_producto: el codigo de cada procedimiento/funcion

    -- Inserta un producto en una categoria existente y devuelve su id.
    PROCEDURE sp_insertar_producto (                                      -- procedimiento sp_insertar_producto del paquete (recibe parametros)
        p_id_categoria    IN  NUMBER,                                     -- parametro de entrada: id categoria
        p_nombre_producto IN  VARCHAR2,                                   -- parametro de entrada: nombre producto
        p_descripcion     IN  VARCHAR2,                                   -- parametro de entrada: descripcion
        p_precio_base     IN  NUMBER,                                     -- parametro de entrada: precio base
        p_imagen_url      IN  VARCHAR2,                                   -- parametro de entrada: imagen url
        p_id_producto     OUT NUMBER                                      -- parametro de salida: id producto
    )                                                                     -- fin de los parametros
    AS                                                                    -- empieza la zona de declaraciones
        e_invalido EXCEPTION;                                             -- excepcion propia para parametros invalidos
        e_padre    EXCEPTION;                                             -- excepcion propia para un padre que no existe
        -- Asocia el error ORA-02291 (llave foranea padre no encontrada) a e_padre
        PRAGMA EXCEPTION_INIT(e_padre, -2291);                            -- liga ORA-02291 (el padre no existe) con e_padre
    BEGIN                                                                 -- inicia la logica del procedimiento
        IF p_id_categoria IS NULL OR p_nombre_producto IS NULL OR TRIM(p_nombre_producto) IS NULL OR p_precio_base IS NULL THEN  -- si falta algun dato obligatorio
            RAISE e_invalido;                                             -- salta al manejador de e_invalido (parametros invalidos)
        END IF;                                                           -- fin del IF

        SELECT seq_producto.NEXTVAL INTO p_id_producto FROM dual;         -- pide el siguiente numero de la secuencia seq_producto (nuevo id) y guarda el resultado en p_id_producto

        INSERT INTO producto (id_producto, id_categoria, nombre_producto, descripcion, precio_base, imagen_url)  -- inserta un registro en la tabla producto
        VALUES (p_id_producto, p_id_categoria, TRIM(p_nombre_producto), p_descripcion, p_precio_base, p_imagen_url);  -- valores que se guardan

        COMMIT;                                                           -- guarda los cambios de forma permanente
    EXCEPTION                                                             -- si algo falla, el control pasa a este manejador de errores
        WHEN e_invalido THEN                                              -- si ocurre: parametros invalidos
            ROLLBACK;                                                     -- deshace los cambios para no dejar datos a medias
            RAISE_APPLICATION_ERROR(-20005, 'sp_insertar_producto: parametros requeridos vacios.');  -- informa el error -20005: parametros invalidos
        WHEN e_padre THEN                                                 -- si ocurre: un padre que no existe
            ROLLBACK;                                                     -- deshace los cambios para no dejar datos a medias
            RAISE_APPLICATION_ERROR(-20004, 'sp_insertar_producto: la categoria indicada no existe.');  -- informa el error -20004: el registro padre no existe
        WHEN DUP_VAL_ON_INDEX THEN                                        -- si ocurre: ya existe un registro con ese valor unico
            ROLLBACK;                                                     -- deshace los cambios para no dejar datos a medias
            RAISE_APPLICATION_ERROR(-20001, 'sp_insertar_producto: el ID o estructura ya existe.');  -- informa el error -20001: duplicado: ya existe un registro con ese valor
        WHEN OTHERS THEN                                                  -- si ocurre: cualquier otro error inesperado
            ROLLBACK;                                                     -- deshace los cambios para no dejar datos a medias
            RAISE_APPLICATION_ERROR(-20999, 'sp_insertar_producto: ' || SQLERRM);  -- informa el error -20999: error inesperado
    END sp_insertar_producto;                                             -- fin del procedimiento

    -- Devuelve un producto por id para el detalle ('N/A' y NULL si no existe).
    PROCEDURE sp_obtener_producto (                                       -- procedimiento sp_obtener_producto del paquete (recibe parametros)
        p_id_producto      IN  producto.id_producto%TYPE,                 -- parametro de entrada: id producto
        p_id_categoria     OUT producto.id_categoria%TYPE,                -- parametro de salida: id categoria
        p_nombre_producto  OUT producto.nombre_producto%TYPE,             -- parametro de salida: nombre producto
        p_descripcion      OUT producto.descripcion%TYPE,                 -- parametro de salida: descripcion
        p_precio_base      OUT producto.precio_base%TYPE,                 -- parametro de salida: precio base
        p_imagen_url       OUT producto.imagen_url%TYPE,                  -- parametro de salida: imagen url
        p_nombre_categoria OUT categoria.nombre_categoria%TYPE            -- parametro de salida: nombre categoria
    )                                                                     -- fin de los parametros
    AS                                                                    -- empieza la zona de declaraciones
    BEGIN                                                                 -- inicia la logica del procedimiento
        SELECT p.id_categoria, p.nombre_producto, p.descripcion, p.precio_base, p.imagen_url, c.nombre_categoria  -- consulta columnas: id_categoria, nombre_producto, descripcion, preci...
          INTO p_id_categoria, p_nombre_producto, p_descripcion, p_precio_base, p_imagen_url, p_nombre_categoria  -- guarda el resultado en p_id_categoria, p_nombre_producto, p_...
          FROM producto p                                                 -- de la tabla producto (alias p)
          JOIN categoria c ON c.id_categoria = p.id_categoria             -- une con la tabla categoria para traer sus datos
         WHERE p.id_producto = p_id_producto;                             -- solo las filas donde p.id_producto = p_id_producto
    EXCEPTION                                                             -- si algo falla, el control pasa a este manejador de errores
        WHEN NO_DATA_FOUND THEN                                           -- si ocurre: el registro buscado no existe
            p_id_categoria     := NULL;                                   -- guarda en p_id_categoria: NULL
            p_nombre_producto  := 'N/A';                                  -- guarda en p_nombre_producto: 'N/A'
            p_descripcion      := NULL;                                   -- guarda en p_descripcion: NULL
            p_precio_base      := NULL;                                   -- guarda en p_precio_base: NULL
            p_imagen_url       := NULL;                                   -- guarda en p_imagen_url: NULL
            p_nombre_categoria := 'N/A';                                  -- guarda en p_nombre_categoria: 'N/A'
        WHEN OTHERS THEN                                                  -- si ocurre: cualquier otro error inesperado
            RAISE_APPLICATION_ERROR(-20999, 'sp_obtener_producto: ' || SQLERRM);  -- informa el error -20999: error inesperado
    END sp_obtener_producto;                                              -- fin del procedimiento

    -- Actualiza los datos de un producto.
    PROCEDURE sp_actualizar_producto (                                    -- procedimiento sp_actualizar_producto del paquete (recibe parametros)
        p_id_producto     IN NUMBER,                                      -- parametro de entrada: id producto
        p_id_categoria    IN NUMBER,                                      -- parametro de entrada: id categoria
        p_nombre_producto IN VARCHAR2,                                    -- parametro de entrada: nombre producto
        p_descripcion     IN VARCHAR2,                                    -- parametro de entrada: descripcion
        p_precio_base     IN NUMBER,                                      -- parametro de entrada: precio base
        p_imagen_url      IN VARCHAR2                                     -- parametro de entrada: imagen url
    )                                                                     -- fin de los parametros
    AS                                                                    -- empieza la zona de declaraciones
        e_invalido EXCEPTION;                                             -- excepcion propia para parametros invalidos
        e_padre    EXCEPTION;                                             -- excepcion propia para un padre que no existe
        PRAGMA EXCEPTION_INIT(e_padre, -2291);                            -- liga ORA-02291 (el padre no existe) con e_padre
    BEGIN                                                                 -- inicia la logica del procedimiento
        IF p_id_producto IS NULL OR p_id_categoria IS NULL OR p_nombre_producto IS NULL OR TRIM(p_nombre_producto) IS NULL OR p_precio_base IS NULL THEN  -- si falta algun dato obligatorio
            RAISE e_invalido;                                             -- salta al manejador de e_invalido (parametros invalidos)
        END IF;                                                           -- fin del IF

        UPDATE producto                                                   -- actualiza la tabla producto
           SET id_categoria    = p_id_categoria,                          -- nuevo valor de id_categoria
               nombre_producto = TRIM(p_nombre_producto),                 -- nuevo valor de nombre_producto
               descripcion     = p_descripcion,                           -- nuevo valor de descripcion
               precio_base     = p_precio_base,                           -- nuevo valor de precio_base
               imagen_url      = p_imagen_url                             -- nuevo valor de imagen_url
         WHERE id_producto     = p_id_producto;                           -- solo las filas donde id_producto = p_id_producto

        IF SQL%ROWCOUNT = 0 THEN                                          -- si no se afecto ninguna fila, el id enviado no existe
            RAISE NO_DATA_FOUND;                                          -- fuerza el error "no existe" para que lo atienda el EXCEPTION
        END IF;                                                           -- fin del IF

        COMMIT;                                                           -- guarda los cambios de forma permanente
    EXCEPTION                                                             -- si algo falla, el control pasa a este manejador de errores
        WHEN e_invalido THEN                                              -- si ocurre: parametros invalidos
            ROLLBACK;                                                     -- deshace los cambios para no dejar datos a medias
            RAISE_APPLICATION_ERROR(-20005, 'sp_actualizar_producto: parametros invalidos.');  -- informa el error -20005: parametros invalidos
        WHEN e_padre THEN                                                 -- si ocurre: un padre que no existe
            ROLLBACK;                                                     -- deshace los cambios para no dejar datos a medias
            RAISE_APPLICATION_ERROR(-20004, 'sp_actualizar_producto: la categoria padre no existe.');  -- informa el error -20004: el registro padre no existe
        WHEN NO_DATA_FOUND THEN                                           -- si ocurre: el registro buscado no existe
            ROLLBACK;                                                     -- deshace los cambios para no dejar datos a medias
            RAISE_APPLICATION_ERROR(-20002, 'sp_actualizar_producto: el producto no existe.');  -- informa el error -20002: el registro no existe
        WHEN OTHERS THEN                                                  -- si ocurre: cualquier otro error inesperado
            ROLLBACK;                                                     -- deshace los cambios para no dejar datos a medias
            RAISE_APPLICATION_ERROR(-20999, 'sp_actualizar_producto: ' || SQLERRM);  -- informa el error -20999: error inesperado
    END sp_actualizar_producto;                                           -- fin del procedimiento

    -- Elimina un producto si no tiene variantes ni pedidos (ORA-02292).
    PROCEDURE sp_eliminar_producto (                                      -- procedimiento sp_eliminar_producto del paquete (recibe parametros)
        p_id_producto IN NUMBER                                           -- parametro de entrada: id producto
    )                                                                     -- fin de los parametros
    AS                                                                    -- empieza la zona de declaraciones
        e_hijos EXCEPTION;                                                -- excepcion propia para registros hijos asociados
        PRAGMA EXCEPTION_INIT(e_hijos, -2292);                            -- liga ORA-02292 (existen registros hijos) con e_hijos
    BEGIN                                                                 -- inicia la logica del procedimiento
        DELETE FROM producto WHERE id_producto = p_id_producto;           -- borra de la tabla producto solo la fila indicada

        IF SQL%ROWCOUNT = 0 THEN                                          -- si no se afecto ninguna fila, el id enviado no existe
            RAISE NO_DATA_FOUND;                                          -- fuerza el error "no existe" para que lo atienda el EXCEPTION
        END IF;                                                           -- fin del IF

        COMMIT;                                                           -- guarda los cambios de forma permanente
    EXCEPTION                                                             -- si algo falla, el control pasa a este manejador de errores
        WHEN e_hijos THEN                                                 -- si ocurre: registros hijos asociados
            ROLLBACK;                                                     -- deshace los cambios para no dejar datos a medias
            RAISE_APPLICATION_ERROR(-20003, 'sp_eliminar_producto: el producto tiene variantes o pedidos dependientes.');  -- informa el error -20003: tiene registros dependientes (hijos)
        WHEN NO_DATA_FOUND THEN                                           -- si ocurre: el registro buscado no existe
            ROLLBACK;                                                     -- deshace los cambios para no dejar datos a medias
            RAISE_APPLICATION_ERROR(-20002, 'sp_eliminar_producto: el producto no existe.');  -- informa el error -20002: el registro no existe
        WHEN OTHERS THEN                                                  -- si ocurre: cualquier otro error inesperado
            ROLLBACK;                                                     -- deshace los cambios para no dejar datos a medias
            RAISE_APPLICATION_ERROR(-20999, 'sp_eliminar_producto: ' || SQLERRM);  -- informa el error -20999: error inesperado
    END sp_eliminar_producto;                                             -- fin del procedimiento

    -- Lista los productos con su categoria (SYS_REFCURSOR).
    PROCEDURE sp_listar_productos (                                       -- procedimiento sp_listar_productos del paquete (recibe parametros)
        p_cursor OUT SYS_REFCURSOR                                        -- cursor de salida con el resultado (lo lee quien llama)
    )                                                                     -- fin de los parametros
    AS                                                                    -- empieza la zona de declaraciones
    BEGIN                                                                 -- inicia la logica del procedimiento
        OPEN p_cursor FOR                                                 -- abre el cursor de salida con la consulta de abajo
        SELECT id_producto, nombre_producto, descripcion, precio_base, imagen_url, id_categoria, nombre_categoria  -- consulta columnas: id_producto, nombre_producto, descripcion, precio...
          FROM v_productos_general                                        -- de la tabla v_productos_general
         ORDER BY id_producto;                                            -- ordena por id_producto
    END sp_listar_productos;                                              -- fin del procedimiento

    -- Lista los productos de una categoria.
    PROCEDURE sp_listar_productos_categoria (                             -- procedimiento sp_listar_productos_categoria del paquete (recibe parametros)
        p_id_categoria IN  producto.id_categoria%TYPE,                    -- parametro de entrada: id categoria
        p_cursor       OUT SYS_REFCURSOR                                  -- cursor de salida con el resultado (lo lee quien llama)
    )                                                                     -- fin de los parametros
    AS                                                                    -- empieza la zona de declaraciones
    BEGIN                                                                 -- inicia la logica del procedimiento
        OPEN p_cursor FOR                                                 -- abre el cursor de salida con la consulta de abajo
        SELECT id_producto, nombre_producto, descripcion, precio_base, imagen_url, id_categoria, nombre_categoria  -- consulta columnas: id_producto, nombre_producto, descripcion, precio...
          FROM v_productos_general                                        -- de la tabla v_productos_general
         WHERE id_categoria = p_id_categoria                              -- solo las filas donde id_categoria = p_id_categoria
         ORDER BY id_producto;                                            -- ordena por id_producto
    END sp_listar_productos_categoria;                                    -- fin del procedimiento
END pkg_producto;  -- fin del cuerpo del paquete
/

-- ----------------------------------------------------------------------------------------------------
-- PAQUETE PKG_TAMANO: CRUD de la tabla tamano
-- ----------------------------------------------------------------------------------------------------
CREATE OR REPLACE PACKAGE pkg_tamano AS  -- especificacion del paquete pkg_tamano: lo que se puede llamar desde afuera

    -- Inserta un tamano nuevo y devuelve su id.
    PROCEDURE sp_insertar_tamano (                                        -- declara el procedimiento sp_insertar_tamano
        p_descripcion IN  VARCHAR2,                                       -- parametro de entrada: descripcion
        p_id_tamano   OUT NUMBER                                          -- parametro de salida: id tamano
    );                                                                    -- fin de los parametros

    -- Devuelve un tamano por id ('N/A' si no existe).
    PROCEDURE sp_obtener_tamano (                                         -- declara el procedimiento sp_obtener_tamano
        p_id_tamano   IN  tamano.id_tamano%TYPE,                          -- parametro de entrada: id tamano
        p_descripcion OUT tamano.descripcion_tamano%TYPE                  -- parametro de salida: descripcion
    );                                                                    -- fin de los parametros

    -- Actualiza la descripcion de un tamano.
    PROCEDURE sp_actualizar_tamano (                                      -- declara el procedimiento sp_actualizar_tamano
        p_id_tamano   IN tamano.id_tamano%TYPE,                           -- parametro de entrada: id tamano
        p_descripcion IN tamano.descripcion_tamano%TYPE                   -- parametro de entrada: descripcion
    );                                                                    -- fin de los parametros

    -- Elimina un tamano si no esta asignado ni usado en pedidos (ORA-02292).
    PROCEDURE sp_eliminar_tamano (                                        -- declara el procedimiento sp_eliminar_tamano
        p_id_tamano IN tamano.id_tamano%TYPE                              -- parametro de entrada: id tamano
    );                                                                    -- fin de los parametros

    -- Lista los tamanos (SYS_REFCURSOR).
    PROCEDURE sp_listar_tamanos (                                         -- declara el procedimiento sp_listar_tamanos
        p_cursor OUT SYS_REFCURSOR                                        -- cursor de salida con el resultado (lo lee quien llama)
    );                                                                    -- fin de los parametros
END pkg_tamano;  -- fin de la especificacion
/

CREATE OR REPLACE PACKAGE BODY pkg_tamano AS  -- cuerpo del paquete pkg_tamano: el codigo de cada procedimiento/funcion

    -- Inserta un tamano nuevo y devuelve su id.
    PROCEDURE sp_insertar_tamano (                                        -- procedimiento sp_insertar_tamano del paquete (recibe parametros)
        p_descripcion IN  VARCHAR2,                                       -- parametro de entrada: descripcion
        p_id_tamano   OUT NUMBER                                          -- parametro de salida: id tamano
    )                                                                     -- fin de los parametros
    AS                                                                    -- empieza la zona de declaraciones
        e_invalido EXCEPTION;                                             -- excepcion propia para parametros invalidos
    BEGIN                                                                 -- inicia la logica del procedimiento
        IF p_descripcion IS NULL OR TRIM(p_descripcion) IS NULL THEN      -- si falta algun dato obligatorio
            RAISE e_invalido;                                             -- salta al manejador de e_invalido (parametros invalidos)
        END IF;                                                           -- fin del IF

        SELECT seq_tamano.NEXTVAL INTO p_id_tamano FROM dual;             -- pide el siguiente numero de la secuencia seq_tamano (nuevo id) y guarda el resultado en p_id_tamano

        INSERT INTO tamano (id_tamano, descripcion_tamano)                -- inserta un registro en la tabla tamano
        VALUES (p_id_tamano, TRIM(p_descripcion));                        -- valores que se guardan

        COMMIT;                                                           -- guarda los cambios de forma permanente
    EXCEPTION                                                             -- si algo falla, el control pasa a este manejador de errores
        WHEN e_invalido THEN                                              -- si ocurre: parametros invalidos
            ROLLBACK;                                                     -- deshace los cambios para no dejar datos a medias
            RAISE_APPLICATION_ERROR(-20005, 'sp_insertar_tamano: la descripcion es obligatoria.');  -- informa el error -20005: parametros invalidos
        WHEN DUP_VAL_ON_INDEX THEN                                        -- si ocurre: ya existe un registro con ese valor unico
            ROLLBACK;                                                     -- deshace los cambios para no dejar datos a medias
            RAISE_APPLICATION_ERROR(-20001, 'sp_insertar_tamano: este tamano ya se encuentra registrado.');  -- informa el error -20001: duplicado: ya existe un registro con ese valor
        WHEN OTHERS THEN                                                  -- si ocurre: cualquier otro error inesperado
            ROLLBACK;                                                     -- deshace los cambios para no dejar datos a medias
            RAISE_APPLICATION_ERROR(-20999, 'sp_insertar_tamano: ' || SQLERRM);  -- informa el error -20999: error inesperado
    END sp_insertar_tamano;                                               -- fin del procedimiento

    -- Devuelve un tamano por id ('N/A' si no existe).
    PROCEDURE sp_obtener_tamano (                                         -- procedimiento sp_obtener_tamano del paquete (recibe parametros)
        p_id_tamano   IN  tamano.id_tamano%TYPE,                          -- parametro de entrada: id tamano
        p_descripcion OUT tamano.descripcion_tamano%TYPE                  -- parametro de salida: descripcion
    )                                                                     -- fin de los parametros
    AS                                                                    -- empieza la zona de declaraciones
    BEGIN                                                                 -- inicia la logica del procedimiento
        SELECT descripcion_tamano                                         -- consulta columnas: descripcion_tamano
          INTO p_descripcion                                              -- guarda el resultado en p_descripcion
          FROM tamano                                                     -- de la tabla tamano
         WHERE id_tamano = p_id_tamano;                                   -- solo las filas donde id_tamano = p_id_tamano
    EXCEPTION                                                             -- si algo falla, el control pasa a este manejador de errores
        WHEN NO_DATA_FOUND THEN                                           -- si ocurre: el registro buscado no existe
            p_descripcion := 'N/A';                                       -- guarda en p_descripcion: 'N/A'
        WHEN OTHERS THEN                                                  -- si ocurre: cualquier otro error inesperado
            RAISE_APPLICATION_ERROR(-20999, 'sp_obtener_tamano: ' || SQLERRM);  -- informa el error -20999: error inesperado
    END sp_obtener_tamano;                                                -- fin del procedimiento

    -- Actualiza la descripcion de un tamano.
    PROCEDURE sp_actualizar_tamano (                                      -- procedimiento sp_actualizar_tamano del paquete (recibe parametros)
        p_id_tamano   IN tamano.id_tamano%TYPE,                           -- parametro de entrada: id tamano
        p_descripcion IN tamano.descripcion_tamano%TYPE                   -- parametro de entrada: descripcion
    )                                                                     -- fin de los parametros
    AS                                                                    -- empieza la zona de declaraciones
        e_invalido EXCEPTION;                                             -- excepcion propia para parametros invalidos
    BEGIN                                                                 -- inicia la logica del procedimiento
        IF p_id_tamano IS NULL OR p_descripcion IS NULL OR TRIM(p_descripcion) IS NULL THEN  -- si falta algun dato obligatorio
            RAISE e_invalido;                                             -- salta al manejador de e_invalido (parametros invalidos)
        END IF;                                                           -- fin del IF

        UPDATE tamano                                                     -- actualiza la tabla tamano
           SET descripcion_tamano = TRIM(p_descripcion)                   -- nuevo valor de descripcion_tamano
         WHERE id_tamano = p_id_tamano;                                   -- solo las filas donde id_tamano = p_id_tamano

        IF SQL%ROWCOUNT = 0 THEN                                          -- si no se afecto ninguna fila, el id enviado no existe
            RAISE NO_DATA_FOUND;                                          -- fuerza el error "no existe" para que lo atienda el EXCEPTION
        END IF;                                                           -- fin del IF

        COMMIT;                                                           -- guarda los cambios de forma permanente
    EXCEPTION                                                             -- si algo falla, el control pasa a este manejador de errores
        WHEN e_invalido THEN                                              -- si ocurre: parametros invalidos
            ROLLBACK;                                                     -- deshace los cambios para no dejar datos a medias
            RAISE_APPLICATION_ERROR(-20005, 'sp_actualizar_tamano: parametros invalidos.');  -- informa el error -20005: parametros invalidos
        WHEN DUP_VAL_ON_INDEX THEN                                        -- si ocurre: ya existe un registro con ese valor unico
            ROLLBACK;                                                     -- deshace los cambios para no dejar datos a medias
            RAISE_APPLICATION_ERROR(-20001, 'sp_actualizar_tamano: ya existe un tamano con esa descripcion.');  -- informa el error -20001: duplicado: ya existe un registro con ese valor
        WHEN NO_DATA_FOUND THEN                                           -- si ocurre: el registro buscado no existe
            ROLLBACK;                                                     -- deshace los cambios para no dejar datos a medias
            RAISE_APPLICATION_ERROR(-20002, 'sp_actualizar_tamano: el tamano no existe.');  -- informa el error -20002: el registro no existe
        WHEN OTHERS THEN                                                  -- si ocurre: cualquier otro error inesperado
            ROLLBACK;                                                     -- deshace los cambios para no dejar datos a medias
            RAISE_APPLICATION_ERROR(-20999, 'sp_actualizar_tamano: ' || SQLERRM);  -- informa el error -20999: error inesperado
    END sp_actualizar_tamano;                                             -- fin del procedimiento

    -- Elimina un tamano si no esta asignado ni usado en pedidos (ORA-02292).
    PROCEDURE sp_eliminar_tamano (                                        -- procedimiento sp_eliminar_tamano del paquete (recibe parametros)
        p_id_tamano IN tamano.id_tamano%TYPE                              -- parametro de entrada: id tamano
    )                                                                     -- fin de los parametros
    AS                                                                    -- empieza la zona de declaraciones
        e_hijos EXCEPTION;                                                -- excepcion propia para registros hijos asociados
        PRAGMA EXCEPTION_INIT(e_hijos, -2292);                            -- liga ORA-02292 (existen registros hijos) con e_hijos
    BEGIN                                                                 -- inicia la logica del procedimiento
        DELETE FROM tamano WHERE id_tamano = p_id_tamano;                 -- borra de la tabla tamano solo la fila indicada

        IF SQL%ROWCOUNT = 0 THEN                                          -- si no se afecto ninguna fila, el id enviado no existe
            RAISE NO_DATA_FOUND;                                          -- fuerza el error "no existe" para que lo atienda el EXCEPTION
        END IF;                                                           -- fin del IF

        COMMIT;                                                           -- guarda los cambios de forma permanente
    EXCEPTION                                                             -- si algo falla, el control pasa a este manejador de errores
        WHEN e_hijos THEN                                                 -- si ocurre: registros hijos asociados
            ROLLBACK;                                                     -- deshace los cambios para no dejar datos a medias
            RAISE_APPLICATION_ERROR(-20003, 'sp_eliminar_tamano: el tamano esta asignado a productos o pedidos.');  -- informa el error -20003: tiene registros dependientes (hijos)
        WHEN NO_DATA_FOUND THEN                                           -- si ocurre: el registro buscado no existe
            ROLLBACK;                                                     -- deshace los cambios para no dejar datos a medias
            RAISE_APPLICATION_ERROR(-20002, 'sp_eliminar_tamano: el tamano no existe.');  -- informa el error -20002: el registro no existe
        WHEN OTHERS THEN                                                  -- si ocurre: cualquier otro error inesperado
            ROLLBACK;                                                     -- deshace los cambios para no dejar datos a medias
            RAISE_APPLICATION_ERROR(-20999, 'sp_eliminar_tamano: ' || SQLERRM);  -- informa el error -20999: error inesperado
    END sp_eliminar_tamano;                                               -- fin del procedimiento

    -- Lista los tamanos (SYS_REFCURSOR).
    PROCEDURE sp_listar_tamanos (                                         -- procedimiento sp_listar_tamanos del paquete (recibe parametros)
        p_cursor OUT SYS_REFCURSOR                                        -- cursor de salida con el resultado (lo lee quien llama)
    )                                                                     -- fin de los parametros
    AS                                                                    -- empieza la zona de declaraciones
    BEGIN                                                                 -- inicia la logica del procedimiento
        OPEN p_cursor FOR                                                 -- abre el cursor de salida con la consulta de abajo
        SELECT id_tamano, descripcion_tamano                              -- consulta columnas: id_tamano, descripcion_tamano
          FROM tamano                                                     -- de la tabla tamano
         ORDER BY id_tamano;                                              -- ordena por id_tamano
    END sp_listar_tamanos;                                                -- fin del procedimiento
END pkg_tamano;  -- fin del cuerpo del paquete
/

-- ----------------------------------------------------------------------------------------------------
-- PAQUETE PKG_MATERIAL: CRUD de la tabla material
-- ----------------------------------------------------------------------------------------------------
CREATE OR REPLACE PACKAGE pkg_material AS  -- especificacion del paquete pkg_material: lo que se puede llamar desde afuera

    -- Inserta un material nuevo y devuelve su id.
    PROCEDURE sp_insertar_material (                                      -- declara el procedimiento sp_insertar_material
    p_nombre      IN  VARCHAR2,                                           -- parametro de entrada: nombre
    p_id_material OUT NUMBER                                              -- parametro de salida: id material
    );                                                                    -- fin de los parametros

    -- Devuelve un material por id ('N/A' si no existe).
    PROCEDURE sp_obtener_material (                                       -- declara el procedimiento sp_obtener_material
        p_id_material IN  material.id_material%TYPE,                      -- parametro de entrada: id material
        p_nombre      OUT material.nombre_material%TYPE                   -- parametro de salida: nombre
    );                                                                    -- fin de los parametros

    -- Actualiza el nombre de un material.
    PROCEDURE sp_actualizar_material (                                    -- declara el procedimiento sp_actualizar_material
        p_id_material IN material.id_material%TYPE,                       -- parametro de entrada: id material
        p_nombre      IN material.nombre_material%TYPE                    -- parametro de entrada: nombre
    );                                                                    -- fin de los parametros

    -- Elimina un material si no esta asignado ni usado en pedidos (ORA-02292).
    PROCEDURE sp_eliminar_material (                                      -- declara el procedimiento sp_eliminar_material
        p_id_material IN material.id_material%TYPE                        -- parametro de entrada: id material
    );                                                                    -- fin de los parametros

    -- Lista los materiales (SYS_REFCURSOR).
    PROCEDURE sp_listar_materiales (                                      -- declara el procedimiento sp_listar_materiales
    p_cursor OUT SYS_REFCURSOR                                            -- cursor de salida con el resultado (lo lee quien llama)
    );                                                                    -- fin de los parametros
END pkg_material;  -- fin de la especificacion
/

CREATE OR REPLACE PACKAGE BODY pkg_material AS  -- cuerpo del paquete pkg_material: el codigo de cada procedimiento/funcion

    -- Inserta un material nuevo y devuelve su id.
    PROCEDURE sp_insertar_material (                                      -- procedimiento sp_insertar_material del paquete (recibe parametros)
    p_nombre      IN  VARCHAR2,                                           -- parametro de entrada: nombre
    p_id_material OUT NUMBER                                              -- parametro de salida: id material
    )                                                                     -- fin de los parametros
    AS                                                                    -- empieza la zona de declaraciones
    e_invalido EXCEPTION;                                                 -- excepcion propia para parametros invalidos
    BEGIN                                                                 -- inicia la logica del procedimiento
    IF p_nombre IS NULL OR TRIM(p_nombre) IS NULL THEN                    -- si falta algun dato obligatorio
    RAISE e_invalido;                                                     -- salta al manejador de e_invalido (parametros invalidos)
    END IF;                                                               -- fin del IF
    SELECT seq_material.NEXTVAL INTO p_id_material FROM dual;             -- pide el siguiente numero de la secuencia seq_material (nuevo id) y guarda el resultado en p_id_material
    INSERT INTO material (id_material, nombre_material)                   -- inserta un registro en la tabla material
    VALUES (p_id_material, TRIM(p_nombre));                               -- valores que se guardan
    COMMIT;                                                               -- guarda los cambios de forma permanente
    EXCEPTION                                                             -- si algo falla, el control pasa a este manejador de errores
    WHEN e_invalido THEN                                                  -- si ocurre: parametros invalidos
    ROLLBACK;                                                             -- deshace los cambios para no dejar datos a medias
    RAISE_APPLICATION_ERROR(-20005, 'sp_insertar_material: el nombre es obligatorio.');  -- informa el error -20005: parametros invalidos
    WHEN DUP_VAL_ON_INDEX THEN                                            -- si ocurre: ya existe un registro con ese valor unico
    ROLLBACK;                                                             -- deshace los cambios para no dejar datos a medias
    RAISE_APPLICATION_ERROR(-20001, 'sp_insertar_material: este material ya se encuentra registrado.');  -- informa el error -20001: duplicado: ya existe un registro con ese valor
    WHEN OTHERS THEN                                                      -- si ocurre: cualquier otro error inesperado
    ROLLBACK;                                                             -- deshace los cambios para no dejar datos a medias
    RAISE_APPLICATION_ERROR(-20999, 'sp_insertar_material: ' || SQLERRM); -- informa el error -20999: error inesperado
    END sp_insertar_material;                                             -- fin del procedimiento

    -- Devuelve un material por id ('N/A' si no existe).
    PROCEDURE sp_obtener_material (                                       -- procedimiento sp_obtener_material del paquete (recibe parametros)
        p_id_material IN  material.id_material%TYPE,                      -- parametro de entrada: id material
        p_nombre      OUT material.nombre_material%TYPE                   -- parametro de salida: nombre
    )                                                                     -- fin de los parametros
    AS                                                                    -- empieza la zona de declaraciones
    BEGIN                                                                 -- inicia la logica del procedimiento
        SELECT nombre_material                                            -- consulta columnas: nombre_material
          INTO p_nombre                                                   -- guarda el resultado en p_nombre
          FROM material                                                   -- de la tabla material
         WHERE id_material = p_id_material;                               -- solo las filas donde id_material = p_id_material
    EXCEPTION                                                             -- si algo falla, el control pasa a este manejador de errores
        WHEN NO_DATA_FOUND THEN                                           -- si ocurre: el registro buscado no existe
            p_nombre := 'N/A';                                            -- guarda en p_nombre: 'N/A'
        WHEN OTHERS THEN                                                  -- si ocurre: cualquier otro error inesperado
            RAISE_APPLICATION_ERROR(-20999, 'sp_obtener_material: ' || SQLERRM);  -- informa el error -20999: error inesperado
    END sp_obtener_material;                                              -- fin del procedimiento

    -- Actualiza el nombre de un material.
    PROCEDURE sp_actualizar_material (                                    -- procedimiento sp_actualizar_material del paquete (recibe parametros)
        p_id_material IN material.id_material%TYPE,                       -- parametro de entrada: id material
        p_nombre      IN material.nombre_material%TYPE                    -- parametro de entrada: nombre
    )                                                                     -- fin de los parametros
    AS                                                                    -- empieza la zona de declaraciones
        e_invalido EXCEPTION;                                             -- excepcion propia para parametros invalidos
    BEGIN                                                                 -- inicia la logica del procedimiento
        IF p_id_material IS NULL OR p_nombre IS NULL OR TRIM(p_nombre) IS NULL THEN  -- si falta algun dato obligatorio
            RAISE e_invalido;                                             -- salta al manejador de e_invalido (parametros invalidos)
        END IF;                                                           -- fin del IF

        UPDATE material                                                   -- actualiza la tabla material
           SET nombre_material = TRIM(p_nombre)                           -- nuevo valor de nombre_material
         WHERE id_material = p_id_material;                               -- solo las filas donde id_material = p_id_material

        IF SQL%ROWCOUNT = 0 THEN                                          -- si no se afecto ninguna fila, el id enviado no existe
            RAISE NO_DATA_FOUND;                                          -- fuerza el error "no existe" para que lo atienda el EXCEPTION
        END IF;                                                           -- fin del IF

        COMMIT;                                                           -- guarda los cambios de forma permanente
    EXCEPTION                                                             -- si algo falla, el control pasa a este manejador de errores
        WHEN e_invalido THEN                                              -- si ocurre: parametros invalidos
            ROLLBACK;                                                     -- deshace los cambios para no dejar datos a medias
            RAISE_APPLICATION_ERROR(-20005, 'sp_actualizar_material: parametros invalidos.');  -- informa el error -20005: parametros invalidos
        WHEN DUP_VAL_ON_INDEX THEN                                        -- si ocurre: ya existe un registro con ese valor unico
            ROLLBACK;                                                     -- deshace los cambios para no dejar datos a medias
            RAISE_APPLICATION_ERROR(-20001, 'sp_actualizar_material: ya existe un material con ese nombre.');  -- informa el error -20001: duplicado: ya existe un registro con ese valor
        WHEN NO_DATA_FOUND THEN                                           -- si ocurre: el registro buscado no existe
            ROLLBACK;                                                     -- deshace los cambios para no dejar datos a medias
            RAISE_APPLICATION_ERROR(-20002, 'sp_actualizar_material: el material no existe.');  -- informa el error -20002: el registro no existe
        WHEN OTHERS THEN                                                  -- si ocurre: cualquier otro error inesperado
            ROLLBACK;                                                     -- deshace los cambios para no dejar datos a medias
            RAISE_APPLICATION_ERROR(-20999, 'sp_actualizar_material: ' || SQLERRM);  -- informa el error -20999: error inesperado
    END sp_actualizar_material;                                           -- fin del procedimiento

    -- Elimina un material si no esta asignado ni usado en pedidos (ORA-02292).
    PROCEDURE sp_eliminar_material (                                      -- procedimiento sp_eliminar_material del paquete (recibe parametros)
        p_id_material IN material.id_material%TYPE                        -- parametro de entrada: id material
    )                                                                     -- fin de los parametros
    AS                                                                    -- empieza la zona de declaraciones
        e_hijos EXCEPTION;                                                -- excepcion propia para registros hijos asociados
        PRAGMA EXCEPTION_INIT(e_hijos, -2292);                            -- liga ORA-02292 (existen registros hijos) con e_hijos
    BEGIN                                                                 -- inicia la logica del procedimiento
        DELETE FROM material WHERE id_material = p_id_material;           -- borra de la tabla material solo la fila indicada

        IF SQL%ROWCOUNT = 0 THEN                                          -- si no se afecto ninguna fila, el id enviado no existe
            RAISE NO_DATA_FOUND;                                          -- fuerza el error "no existe" para que lo atienda el EXCEPTION
        END IF;                                                           -- fin del IF

        COMMIT;                                                           -- guarda los cambios de forma permanente
    EXCEPTION                                                             -- si algo falla, el control pasa a este manejador de errores
        WHEN e_hijos THEN                                                 -- si ocurre: registros hijos asociados
            ROLLBACK;                                                     -- deshace los cambios para no dejar datos a medias
            RAISE_APPLICATION_ERROR(-20003, 'sp_eliminar_material: el material esta asignado a productos o pedidos.');  -- informa el error -20003: tiene registros dependientes (hijos)
        WHEN NO_DATA_FOUND THEN                                           -- si ocurre: el registro buscado no existe
            ROLLBACK;                                                     -- deshace los cambios para no dejar datos a medias
            RAISE_APPLICATION_ERROR(-20002, 'sp_eliminar_material: el material no existe.');  -- informa el error -20002: el registro no existe
        WHEN OTHERS THEN                                                  -- si ocurre: cualquier otro error inesperado
            ROLLBACK;                                                     -- deshace los cambios para no dejar datos a medias
            RAISE_APPLICATION_ERROR(-20999, 'sp_eliminar_material: ' || SQLERRM);  -- informa el error -20999: error inesperado
    END sp_eliminar_material;                                             -- fin del procedimiento

    -- Lista los materiales (SYS_REFCURSOR).
    PROCEDURE sp_listar_materiales (                                      -- procedimiento sp_listar_materiales del paquete (recibe parametros)
    p_cursor OUT SYS_REFCURSOR                                            -- cursor de salida con el resultado (lo lee quien llama)
    )                                                                     -- fin de los parametros
    AS                                                                    -- empieza la zona de declaraciones
    BEGIN                                                                 -- inicia la logica del procedimiento
    OPEN p_cursor FOR                                                     -- abre el cursor de salida con la consulta de abajo
    SELECT id_material, nombre_material                                   -- consulta columnas: id_material, nombre_material
    FROM material                                                         -- de la tabla material
    ORDER BY id_material;                                                 -- ordena por id_material
    END sp_listar_materiales;                                             -- fin del procedimiento
END pkg_material;  -- fin del cuerpo del paquete
/

-- ----------------------------------------------------------------------------------------------------
-- PAQUETE PKG_PRODUCTO_TAMANO: CRUD de la tabla producto_tamano (y listado de variantes)
-- ----------------------------------------------------------------------------------------------------
CREATE OR REPLACE PACKAGE pkg_producto_tamano AS  -- especificacion del paquete pkg_producto_tamano: lo que se puede llamar desde afuera

    -- Asigna un tamano a un producto con su ajuste de precio.
    PROCEDURE sp_asignar_producto_tamano (                                -- declara el procedimiento sp_asignar_producto_tamano
    p_id_producto         IN  NUMBER,                                     -- parametro de entrada: id producto
    p_id_tamano           IN  NUMBER,                                     -- parametro de entrada: id tamano
    p_ajuste_precio       IN  NUMBER,                                     -- parametro de entrada: ajuste precio
    p_id_producto_tamano  OUT NUMBER                                      -- parametro de salida: id producto tamano
    );                                                                    -- fin de los parametros

    -- Cambia el ajuste de precio de un tamano de un producto.
    PROCEDURE sp_actualizar_producto_tamano (                             -- declara el procedimiento sp_actualizar_producto_tamano
        p_id_producto_tamano IN producto_tamano.id_producto_tamano%TYPE,  -- parametro de entrada: id producto tamano
        p_ajuste_precio      IN producto_tamano.ajuste_precio%TYPE        -- parametro de entrada: ajuste precio
    );                                                                    -- fin de los parametros

    -- Quita un tamano de un producto (los pedidos ya hechos lo conservan).
    PROCEDURE sp_eliminar_producto_tamano (                               -- declara el procedimiento sp_eliminar_producto_tamano
        p_id_producto_tamano IN producto_tamano.id_producto_tamano%TYPE   -- parametro de entrada: id producto tamano
    );                                                                    -- fin de los parametros

    -- Lista los tamanos de un producto con su ajuste de precio.
    PROCEDURE sp_listar_producto_tamanos (                                -- declara el procedimiento sp_listar_producto_tamanos
        p_id_producto IN  producto_tamano.id_producto%TYPE,               -- parametro de entrada: id producto
        p_cursor      OUT SYS_REFCURSOR                                   -- cursor de salida con el resultado (lo lee quien llama)
    );                                                                    -- fin de los parametros

    -- Lista las variantes (tamano y material) de un producto con su precio final.
    PROCEDURE sp_listar_variantes (                                       -- declara el procedimiento sp_listar_variantes
    p_id_producto IN  NUMBER,                                             -- parametro de entrada: id producto
    p_cursor      OUT SYS_REFCURSOR                                       -- cursor de salida con el resultado (lo lee quien llama)
    );                                                                    -- fin de los parametros
END pkg_producto_tamano;  -- fin de la especificacion
/

CREATE OR REPLACE PACKAGE BODY pkg_producto_tamano AS  -- cuerpo del paquete pkg_producto_tamano: el codigo de cada procedimiento/funcion

    -- Asigna un tamano a un producto con su ajuste de precio.
    PROCEDURE sp_asignar_producto_tamano (                                -- procedimiento sp_asignar_producto_tamano del paquete (recibe parametros)
    p_id_producto         IN  NUMBER,                                     -- parametro de entrada: id producto
    p_id_tamano           IN  NUMBER,                                     -- parametro de entrada: id tamano
    p_ajuste_precio       IN  NUMBER,                                     -- parametro de entrada: ajuste precio
    p_id_producto_tamano  OUT NUMBER                                      -- parametro de salida: id producto tamano
    )                                                                     -- fin de los parametros
    AS                                                                    -- empieza la zona de declaraciones
    e_invalido EXCEPTION;                                                 -- excepcion propia para parametros invalidos
    e_padre    EXCEPTION;                                                 -- excepcion propia para un padre que no existe
    PRAGMA EXCEPTION_INIT(e_padre, -2291);                                -- liga ORA-02291 (el padre no existe) con e_padre
    BEGIN                                                                 -- inicia la logica del procedimiento
    IF p_id_producto IS NULL OR p_id_tamano IS NULL OR p_ajuste_precio IS NULL THEN  -- si falta algun dato obligatorio
    RAISE e_invalido;                                                     -- salta al manejador de e_invalido (parametros invalidos)
    END IF;                                                               -- fin del IF
    SELECT seq_producto_tamano.NEXTVAL INTO p_id_producto_tamano FROM dual;  -- pide el siguiente numero de la secuencia seq_producto_tamano (nuevo id) y guarda el resultado en p_id_producto_tamano
    INSERT INTO producto_tamano (id_producto_tamano, id_producto, id_tamano, ajuste_precio)  -- inserta un registro en la tabla producto_tamano
    VALUES (p_id_producto_tamano, p_id_producto, p_id_tamano, p_ajuste_precio);  -- valores que se guardan
    COMMIT;                                                               -- guarda los cambios de forma permanente
    EXCEPTION                                                             -- si algo falla, el control pasa a este manejador de errores
    WHEN e_invalido THEN                                                  -- si ocurre: parametros invalidos
    ROLLBACK;                                                             -- deshace los cambios para no dejar datos a medias
    RAISE_APPLICATION_ERROR(-20005, 'sp_asignar_producto_tamano: parametros nulos.');  -- informa el error -20005: parametros invalidos
    -- Valida que tanto el producto como el tamano existan previamente
    WHEN e_padre THEN                                                     -- si ocurre: un padre que no existe
    ROLLBACK;                                                             -- deshace los cambios para no dejar datos a medias
    RAISE_APPLICATION_ERROR(-20004, 'sp_asignar_producto_tamano: producto o tamano inexistente.');  -- informa el error -20004: el registro padre no existe
    -- Impide asignar dos veces el mismo tamano al mismo producto
    WHEN DUP_VAL_ON_INDEX THEN                                            -- si ocurre: ya existe un registro con ese valor unico
    ROLLBACK;                                                             -- deshace los cambios para no dejar datos a medias
    RAISE_APPLICATION_ERROR(-20001, 'sp_asignar_producto_tamano: relacion ya registrada.');  -- informa el error -20001: duplicado: ya existe un registro con ese valor
    WHEN OTHERS THEN                                                      -- si ocurre: cualquier otro error inesperado
    ROLLBACK;                                                             -- deshace los cambios para no dejar datos a medias
    RAISE_APPLICATION_ERROR(-20999, 'sp_asignar_producto_tamano: ' || SQLERRM);  -- informa el error -20999: error inesperado
    END sp_asignar_producto_tamano;                                       -- fin del procedimiento

    -- Cambia el ajuste de precio de un tamano de un producto.
    PROCEDURE sp_actualizar_producto_tamano (                             -- procedimiento sp_actualizar_producto_tamano del paquete (recibe parametros)
        p_id_producto_tamano IN producto_tamano.id_producto_tamano%TYPE,  -- parametro de entrada: id producto tamano
        p_ajuste_precio      IN producto_tamano.ajuste_precio%TYPE        -- parametro de entrada: ajuste precio
    )                                                                     -- fin de los parametros
    AS                                                                    -- empieza la zona de declaraciones
        e_invalido EXCEPTION;                                             -- excepcion propia para parametros invalidos
    BEGIN                                                                 -- inicia la logica del procedimiento
        IF p_id_producto_tamano IS NULL OR p_ajuste_precio IS NULL THEN   -- si falta algun dato obligatorio
            RAISE e_invalido;                                             -- salta al manejador de e_invalido (parametros invalidos)
        END IF;                                                           -- fin del IF

        UPDATE producto_tamano                                            -- actualiza la tabla producto_tamano
           SET ajuste_precio = p_ajuste_precio                            -- nuevo valor de ajuste_precio
         WHERE id_producto_tamano = p_id_producto_tamano;                 -- solo las filas donde id_producto_tamano = p_id_producto_tamano

        IF SQL%ROWCOUNT = 0 THEN                                          -- si no se afecto ninguna fila, el id enviado no existe
            RAISE NO_DATA_FOUND;                                          -- fuerza el error "no existe" para que lo atienda el EXCEPTION
        END IF;                                                           -- fin del IF

        COMMIT;                                                           -- guarda los cambios de forma permanente
    EXCEPTION                                                             -- si algo falla, el control pasa a este manejador de errores
        WHEN e_invalido THEN                                              -- si ocurre: parametros invalidos
            ROLLBACK;                                                     -- deshace los cambios para no dejar datos a medias
            RAISE_APPLICATION_ERROR(-20005, 'sp_actualizar_producto_tamano: parametros invalidos.');  -- informa el error -20005: parametros invalidos
        WHEN NO_DATA_FOUND THEN                                           -- si ocurre: el registro buscado no existe
            ROLLBACK;                                                     -- deshace los cambios para no dejar datos a medias
            RAISE_APPLICATION_ERROR(-20002, 'sp_actualizar_producto_tamano: la asignacion no existe.');  -- informa el error -20002: el registro no existe
        WHEN OTHERS THEN                                                  -- si ocurre: cualquier otro error inesperado
            ROLLBACK;                                                     -- deshace los cambios para no dejar datos a medias
            RAISE_APPLICATION_ERROR(-20999, 'sp_actualizar_producto_tamano: ' || SQLERRM);  -- informa el error -20999: error inesperado
    END sp_actualizar_producto_tamano;                                    -- fin del procedimiento

    -- Quita un tamano de un producto (los pedidos ya hechos lo conservan).
    PROCEDURE sp_eliminar_producto_tamano (                               -- procedimiento sp_eliminar_producto_tamano del paquete (recibe parametros)
        p_id_producto_tamano IN producto_tamano.id_producto_tamano%TYPE   -- parametro de entrada: id producto tamano
    )                                                                     -- fin de los parametros
    AS                                                                    -- empieza la zona de declaraciones
    BEGIN                                                                 -- inicia la logica del procedimiento
        DELETE FROM producto_tamano WHERE id_producto_tamano = p_id_producto_tamano;  -- borra de la tabla producto_tamano solo la fila indicada

        IF SQL%ROWCOUNT = 0 THEN                                          -- si no se afecto ninguna fila, el id enviado no existe
            RAISE NO_DATA_FOUND;                                          -- fuerza el error "no existe" para que lo atienda el EXCEPTION
        END IF;                                                           -- fin del IF

        COMMIT;                                                           -- guarda los cambios de forma permanente
    EXCEPTION                                                             -- si algo falla, el control pasa a este manejador de errores
        WHEN NO_DATA_FOUND THEN                                           -- si ocurre: el registro buscado no existe
            ROLLBACK;                                                     -- deshace los cambios para no dejar datos a medias
            RAISE_APPLICATION_ERROR(-20002, 'sp_eliminar_producto_tamano: la asignacion no existe.');  -- informa el error -20002: el registro no existe
        WHEN OTHERS THEN                                                  -- si ocurre: cualquier otro error inesperado
            ROLLBACK;                                                     -- deshace los cambios para no dejar datos a medias
            RAISE_APPLICATION_ERROR(-20999, 'sp_eliminar_producto_tamano: ' || SQLERRM);  -- informa el error -20999: error inesperado
    END sp_eliminar_producto_tamano;                                      -- fin del procedimiento

    -- Lista los tamanos de un producto con su ajuste de precio.
    PROCEDURE sp_listar_producto_tamanos (                                -- procedimiento sp_listar_producto_tamanos del paquete (recibe parametros)
        p_id_producto IN  producto_tamano.id_producto%TYPE,               -- parametro de entrada: id producto
        p_cursor      OUT SYS_REFCURSOR                                   -- cursor de salida con el resultado (lo lee quien llama)
    )                                                                     -- fin de los parametros
    AS                                                                    -- empieza la zona de declaraciones
    BEGIN                                                                 -- inicia la logica del procedimiento
        OPEN p_cursor FOR                                                 -- abre el cursor de salida con la consulta de abajo
        SELECT pt.id_producto_tamano, pt.id_tamano, t.descripcion_tamano, pt.ajuste_precio  -- consulta columnas: id_producto_tamano, id_tamano, descripcion_tamano...
          FROM producto_tamano pt                                         -- de la tabla producto_tamano (alias pt)
          JOIN tamano t ON t.id_tamano = pt.id_tamano                     -- une con la tabla tamano para traer sus datos
         WHERE pt.id_producto = p_id_producto                             -- solo las filas donde pt.id_producto = p_id_producto
         ORDER BY pt.id_tamano;                                           -- ordena por pt.id_tamano
    END sp_listar_producto_tamanos;                                       -- fin del procedimiento

    -- Lista las variantes (tamano y material) de un producto con su precio final.
    PROCEDURE sp_listar_variantes (                                       -- procedimiento sp_listar_variantes del paquete (recibe parametros)
    p_id_producto IN  NUMBER,                                             -- parametro de entrada: id producto
    p_cursor      OUT SYS_REFCURSOR                                       -- cursor de salida con el resultado (lo lee quien llama)
    )                                                                     -- fin de los parametros
    AS                                                                    -- empieza la zona de declaraciones
    BEGIN                                                                 -- inicia la logica del procedimiento
    OPEN p_cursor FOR                                                     -- abre el cursor de salida con la consulta de abajo
    SELECT id_producto, nombre_producto, nombre_categoria, id_tamano, descripcion_tamano,  -- consulta columnas: id_producto, nombre_producto, nombre_categoria, i...
    id_material, nombre_material, precio_base, ajuste_precio, precio_final  -- columnas: id_material, nombre_material, precio_base, ajuste...
    FROM v_variantes_producto                                             -- de la tabla v_variantes_producto
    WHERE id_producto = p_id_producto;                                    -- solo las filas donde id_producto = p_id_producto
    END sp_listar_variantes;                                              -- fin del procedimiento
END pkg_producto_tamano;  -- fin del cuerpo del paquete
/

-- ----------------------------------------------------------------------------------------------------
-- PAQUETE PKG_PRODUCTO_MATERIAL: CRUD de la tabla producto_material
-- ----------------------------------------------------------------------------------------------------
CREATE OR REPLACE PACKAGE pkg_producto_material AS  -- especificacion del paquete pkg_producto_material: lo que se puede llamar desde afuera

    -- Asigna un material a un producto (llave compuesta).
    PROCEDURE sp_asignar_producto_material (                              -- declara el procedimiento sp_asignar_producto_material
    p_id_producto IN NUMBER,                                              -- parametro de entrada: id producto
    p_id_material IN NUMBER                                               -- parametro de entrada: id material
    );                                                                    -- fin de los parametros

    -- Quita un material de un producto (los pedidos ya hechos lo conservan).
    PROCEDURE sp_eliminar_producto_material (                             -- declara el procedimiento sp_eliminar_producto_material
        p_id_producto IN producto_material.id_producto%TYPE,              -- parametro de entrada: id producto
        p_id_material IN producto_material.id_material%TYPE               -- parametro de entrada: id material
    );                                                                    -- fin de los parametros

    -- Lista los materiales permitidos de un producto.
    PROCEDURE sp_listar_producto_materiales (                             -- declara el procedimiento sp_listar_producto_materiales
        p_id_producto IN  producto_material.id_producto%TYPE,             -- parametro de entrada: id producto
        p_cursor      OUT SYS_REFCURSOR                                   -- cursor de salida con el resultado (lo lee quien llama)
    );                                                                    -- fin de los parametros
END pkg_producto_material;  -- fin de la especificacion
/

CREATE OR REPLACE PACKAGE BODY pkg_producto_material AS  -- cuerpo del paquete pkg_producto_material: el codigo de cada procedimiento/funcion

    -- Asigna un material a un producto (llave compuesta).
    PROCEDURE sp_asignar_producto_material (                              -- procedimiento sp_asignar_producto_material del paquete (recibe parametros)
    p_id_producto IN NUMBER,                                              -- parametro de entrada: id producto
    p_id_material IN NUMBER                                               -- parametro de entrada: id material
    )                                                                     -- fin de los parametros
    AS                                                                    -- empieza la zona de declaraciones
    e_invalido EXCEPTION;                                                 -- excepcion propia para parametros invalidos
    e_padre    EXCEPTION;                                                 -- excepcion propia para un padre que no existe
    PRAGMA EXCEPTION_INIT(e_padre, -2291);                                -- liga ORA-02291 (el padre no existe) con e_padre
    BEGIN                                                                 -- inicia la logica del procedimiento
    IF p_id_producto IS NULL OR p_id_material IS NULL THEN                -- si falta algun dato obligatorio
    RAISE e_invalido;                                                     -- salta al manejador de e_invalido (parametros invalidos)
    END IF;                                                               -- fin del IF
    INSERT INTO producto_material (id_producto, id_material)              -- inserta un registro en la tabla producto_material
    VALUES (p_id_producto, p_id_material);                                -- valores que se guardan
    COMMIT;                                                               -- guarda los cambios de forma permanente
    EXCEPTION                                                             -- si algo falla, el control pasa a este manejador de errores
    WHEN e_invalido THEN                                                  -- si ocurre: parametros invalidos
    ROLLBACK;                                                             -- deshace los cambios para no dejar datos a medias
    RAISE_APPLICATION_ERROR(-20005, 'sp_asignar_producto_material: parametros vacios.');  -- informa el error -20005: parametros invalidos
    WHEN e_padre THEN                                                     -- si ocurre: un padre que no existe
    ROLLBACK;                                                             -- deshace los cambios para no dejar datos a medias
    RAISE_APPLICATION_ERROR(-20004, 'sp_asignar_producto_material: producto o material inexistente.');  -- informa el error -20004: el registro padre no existe
    WHEN DUP_VAL_ON_INDEX THEN                                            -- si ocurre: ya existe un registro con ese valor unico
    ROLLBACK;                                                             -- deshace los cambios para no dejar datos a medias
    RAISE_APPLICATION_ERROR(-20001, 'sp_asignar_producto_material: relacion ya registrada.');  -- informa el error -20001: duplicado: ya existe un registro con ese valor
    WHEN OTHERS THEN                                                      -- si ocurre: cualquier otro error inesperado
    ROLLBACK;                                                             -- deshace los cambios para no dejar datos a medias
    RAISE_APPLICATION_ERROR(-20999, 'sp_asignar_producto_material: ' || SQLERRM);  -- informa el error -20999: error inesperado
    END sp_asignar_producto_material;                                     -- fin del procedimiento

    -- Quita un material de un producto (los pedidos ya hechos lo conservan).
    PROCEDURE sp_eliminar_producto_material (                             -- procedimiento sp_eliminar_producto_material del paquete (recibe parametros)
        p_id_producto IN producto_material.id_producto%TYPE,              -- parametro de entrada: id producto
        p_id_material IN producto_material.id_material%TYPE               -- parametro de entrada: id material
    )                                                                     -- fin de los parametros
    AS                                                                    -- empieza la zona de declaraciones
    BEGIN                                                                 -- inicia la logica del procedimiento
        DELETE FROM producto_material                                     -- borra registros de la tabla producto_material
         WHERE id_producto = p_id_producto                                -- solo las filas donde id_producto = p_id_producto
           AND id_material = p_id_material;                               -- ademas: id_material = p_id_material

        IF SQL%ROWCOUNT = 0 THEN                                          -- si no se afecto ninguna fila, el id enviado no existe
            RAISE NO_DATA_FOUND;                                          -- fuerza el error "no existe" para que lo atienda el EXCEPTION
        END IF;                                                           -- fin del IF

        COMMIT;                                                           -- guarda los cambios de forma permanente
    EXCEPTION                                                             -- si algo falla, el control pasa a este manejador de errores
        WHEN NO_DATA_FOUND THEN                                           -- si ocurre: el registro buscado no existe
            ROLLBACK;                                                     -- deshace los cambios para no dejar datos a medias
            RAISE_APPLICATION_ERROR(-20002, 'sp_eliminar_producto_material: la asignacion no existe.');  -- informa el error -20002: el registro no existe
        WHEN OTHERS THEN                                                  -- si ocurre: cualquier otro error inesperado
            ROLLBACK;                                                     -- deshace los cambios para no dejar datos a medias
            RAISE_APPLICATION_ERROR(-20999, 'sp_eliminar_producto_material: ' || SQLERRM);  -- informa el error -20999: error inesperado
    END sp_eliminar_producto_material;                                    -- fin del procedimiento

    -- Lista los materiales permitidos de un producto.
    PROCEDURE sp_listar_producto_materiales (                             -- procedimiento sp_listar_producto_materiales del paquete (recibe parametros)
        p_id_producto IN  producto_material.id_producto%TYPE,             -- parametro de entrada: id producto
        p_cursor      OUT SYS_REFCURSOR                                   -- cursor de salida con el resultado (lo lee quien llama)
    )                                                                     -- fin de los parametros
    AS                                                                    -- empieza la zona de declaraciones
    BEGIN                                                                 -- inicia la logica del procedimiento
        OPEN p_cursor FOR                                                 -- abre el cursor de salida con la consulta de abajo
        SELECT pm.id_material, m.nombre_material                          -- consulta columnas: id_material, nombre_material
          FROM producto_material pm                                       -- de la tabla producto_material (alias pm)
          JOIN material m ON m.id_material = pm.id_material               -- une con la tabla material para traer sus datos
         WHERE pm.id_producto = p_id_producto                             -- solo las filas donde pm.id_producto = p_id_producto
         ORDER BY pm.id_material;                                         -- ordena por pm.id_material
    END sp_listar_producto_materiales;                                    -- fin del procedimiento
END pkg_producto_material;  -- fin del cuerpo del paquete
/

-- ----------------------------------------------------------------------------------------------------
-- PAQUETE PKG_REPORTES_CATALOGO: Reporte con cursor del modulo catalogo
-- ----------------------------------------------------------------------------------------------------
CREATE OR REPLACE PACKAGE pkg_reportes_catalogo AS  -- especificacion del paquete pkg_reportes_catalogo: lo que se puede llamar desde afuera

    -- Reporte con cursor explicito: productos por categoria, y resumen para Java.
    PROCEDURE sp_reporte_catalogo_interno (                               -- declara el procedimiento sp_reporte_catalogo_interno
        p_cursor_resumen OUT SYS_REFCURSOR                                -- cursor de salida con el resultado (lo lee quien llama)
    );                                                                    -- fin de los parametros
END pkg_reportes_catalogo;  -- fin de la especificacion
/

CREATE OR REPLACE PACKAGE BODY pkg_reportes_catalogo AS  -- cuerpo del paquete pkg_reportes_catalogo: el codigo de cada procedimiento/funcion

    -- Reporte con cursor explicito: productos por categoria, y resumen para Java.
    PROCEDURE sp_reporte_catalogo_interno (                               -- procedimiento sp_reporte_catalogo_interno del paquete (recibe parametros)
        p_cursor_resumen OUT SYS_REFCURSOR                                -- cursor de salida con el resultado (lo lee quien llama)
    )                                                                     -- fin de los parametros
    AS                                                                    -- empieza la zona de declaraciones
        -- Declaracion del cursor que obtiene todas las categorias
        CURSOR c_categorias IS                                            -- cursor explicito c_categorias: recorre las filas de la consulta de abajo
            SELECT id_categoria, nombre_categoria                         -- consulta columnas: id_categoria, nombre_categoria
              FROM categoria                                              -- de la tabla categoria
             ORDER BY id_categoria;                                       -- ordena por id_categoria

        -- Variables locales para almacenar cada fila extraida
        v_id_cat   categoria.id_categoria%TYPE;                           -- variable local id cat (categoria.id_categoria%TYPE)
        v_nom_cat  categoria.nombre_categoria%TYPE;                       -- variable local nom cat (categoria.nombre_categoria%TYPE)
        v_conteo   NUMBER;                                                -- variable local conteo (NUMBER)
    BEGIN                                                                 -- inicia la logica del procedimiento
        -- Apertura del cursor
        OPEN c_categorias;                                                -- abre el cursor c_categorias

        -- Ciclo de lectura
        LOOP                                                              -- inicio del ciclo
            FETCH c_categorias INTO v_id_cat, v_nom_cat;                  -- lee una fila del cursor c_categorias
            EXIT WHEN c_categorias%NOTFOUND;                              -- sale del ciclo cuando ya no hay mas filas

            -- Invoca la funcion escalar para contar los productos categoria
            v_conteo := pkg_funciones_catalogo.fn_contar_productos_categoria(v_id_cat);  -- guarda en v_conteo: pkg_funciones_catalogo.fn_contar_pr...

            -- Imprime el resultado en la consola DBMS Output
            DBMS_OUTPUT.PUT_LINE('PROCESAMIENTO CURSOR -> Categoria: ' || v_nom_cat || ' | Productos asociados: ' || v_conteo);  -- imprime el resultado en pantalla
        END LOOP;                                                         -- fin del ciclo

        -- Cierre del cursor
        CLOSE c_categorias;                                               -- cierra el cursor c_categorias

        -- Apertura del cursor salida para consumo directo desde Java / Spring Boot
        OPEN p_cursor_resumen FOR                                         -- abre el cursor de salida con la consulta de abajo
            SELECT c.id_categoria,                                        -- consulta columnas: id_categoria
                   c.nombre_categoria,                                    -- columnas: nombre_categoria
                   COUNT(p.id_producto) AS cant_productos,                -- cuenta los registros (cant_productos)
                   NVL(AVG(p.precio_base), 0) AS precio_promedio_base     -- calcula el promedio (precio_promedio_base)
              FROM categoria c                                            -- de la tabla categoria (alias c)
              LEFT JOIN producto p ON p.id_categoria = c.id_categoria     -- une con la tabla producto para traer sus datos
             GROUP BY c.id_categoria, c.nombre_categoria                  -- agrupa por c.id_categoria, c.nombre_categoria
             ORDER BY c.id_categoria;                                     -- ordena por c.id_categoria
    EXCEPTION                                                             -- si algo falla, el control pasa a este manejador de errores
        -- Proteccion: Si ocurre un fallo a mitad del ciclo, cierra el cursor si quedo abierto
        WHEN OTHERS THEN                                                  -- si ocurre: cualquier otro error inesperado
            IF c_categorias%ISOPEN THEN                                   -- comprueba: c_categorias%ISOPEN
                CLOSE c_categorias;                                       -- cierra el cursor c_categorias
            END IF;                                                       -- fin del IF
            RAISE_APPLICATION_ERROR(-20999, 'sp_reporte_catalogo_interno: ' || SQLERRM);  -- informa el error -20999: error inesperado
    END sp_reporte_catalogo_interno;                                      -- fin del procedimiento
END pkg_reportes_catalogo;  -- fin del cuerpo del paquete
/

-- ----------------------------------------------------------------------------------------------------
-- PAQUETE PKG_ESTADO_PEDIDO: CRUD de la tabla estado_pedido
-- ----------------------------------------------------------------------------------------------------
CREATE OR REPLACE PACKAGE pkg_estado_pedido AS  -- especificacion del paquete pkg_estado_pedido: lo que se puede llamar desde afuera

    -- Inserta un estado de pedido nuevo y devuelve su id.
    PROCEDURE sp_insertar_estado_pedido (                                 -- declara el procedimiento sp_insertar_estado_pedido
        p_nombre    IN  VARCHAR2,                                         -- parametro de entrada: nombre
        p_id_estado OUT NUMBER                                            -- parametro de salida: id estado
    );                                                                    -- fin de los parametros

    -- Renombra un estado (los 6 estados base no se pueden renombrar).
    PROCEDURE sp_actualizar_estado_pedido (                               -- declara el procedimiento sp_actualizar_estado_pedido
        p_id_estado IN NUMBER,                                            -- parametro de entrada: id estado
        p_nombre    IN VARCHAR2                                           -- parametro de entrada: nombre
    );                                                                    -- fin de los parametros

    -- Elimina un estado (no los base ni uno con pedidos).
    PROCEDURE sp_eliminar_estado_pedido (                                 -- declara el procedimiento sp_eliminar_estado_pedido
        p_id_estado IN NUMBER                                             -- parametro de entrada: id estado
    );                                                                    -- fin de los parametros

    -- Lista los estados de pedido (SYS_REFCURSOR).
    PROCEDURE sp_listar_estados_pedido (                                  -- declara el procedimiento sp_listar_estados_pedido
        p_cursor OUT SYS_REFCURSOR                                        -- cursor de salida con el resultado (lo lee quien llama)
    );                                                                    -- fin de los parametros
END pkg_estado_pedido;  -- fin de la especificacion
/

CREATE OR REPLACE PACKAGE BODY pkg_estado_pedido AS  -- cuerpo del paquete pkg_estado_pedido: el codigo de cada procedimiento/funcion

    -- Inserta un estado de pedido nuevo y devuelve su id.
    PROCEDURE sp_insertar_estado_pedido (                                 -- procedimiento sp_insertar_estado_pedido del paquete (recibe parametros)
        p_nombre    IN  VARCHAR2,                                         -- parametro de entrada: nombre
        p_id_estado OUT NUMBER                                            -- parametro de salida: id estado
    )                                                                     -- fin de los parametros
    AS                                                                    -- empieza la zona de declaraciones
        e_invalido EXCEPTION;                                             -- excepcion propia para parametros invalidos
    BEGIN                                                                 -- inicia la logica del procedimiento
        IF p_nombre IS NULL OR TRIM(p_nombre) IS NULL THEN                -- si falta algun dato obligatorio
            RAISE e_invalido;                                             -- salta al manejador de e_invalido (parametros invalidos)
        END IF;                                                           -- fin del IF

        SELECT seq_estado_pedido.NEXTVAL INTO p_id_estado FROM dual;      -- pide el siguiente numero de la secuencia seq_estado_pedido (nuevo id) y guarda el resultado en p_id_estado

        INSERT INTO estado_pedido (id_estado, nombre_estado)              -- inserta un registro en la tabla estado_pedido
        VALUES (p_id_estado, TRIM(p_nombre));                             -- valores que se guardan

        COMMIT;                                                           -- guarda los cambios de forma permanente
    EXCEPTION                                                             -- si algo falla, el control pasa a este manejador de errores
        WHEN e_invalido THEN                                              -- si ocurre: parametros invalidos
            ROLLBACK;                                                     -- deshace los cambios para no dejar datos a medias
            RAISE_APPLICATION_ERROR(-20005, 'sp_insertar_estado_pedido: el nombre es obligatorio.');  -- informa el error -20005: parametros invalidos
        WHEN DUP_VAL_ON_INDEX THEN                                        -- si ocurre: ya existe un registro con ese valor unico
            ROLLBACK;                                                     -- deshace los cambios para no dejar datos a medias
            RAISE_APPLICATION_ERROR(-20001, 'sp_insertar_estado_pedido: ya existe un estado con ese nombre.');  -- informa el error -20001: duplicado: ya existe un registro con ese valor
        WHEN OTHERS THEN                                                  -- si ocurre: cualquier otro error inesperado
            ROLLBACK;                                                     -- deshace los cambios para no dejar datos a medias
            RAISE_APPLICATION_ERROR(-20999, 'sp_insertar_estado_pedido: ' || SQLERRM);  -- informa el error -20999: error inesperado
    END sp_insertar_estado_pedido;                                        -- fin del procedimiento

    -- Renombra un estado (los 6 estados base no se pueden renombrar).
    PROCEDURE sp_actualizar_estado_pedido (                               -- procedimiento sp_actualizar_estado_pedido del paquete (recibe parametros)
        p_id_estado IN NUMBER,                                            -- parametro de entrada: id estado
        p_nombre    IN VARCHAR2                                           -- parametro de entrada: nombre
    )                                                                     -- fin de los parametros
    AS                                                                    -- empieza la zona de declaraciones
        e_invalido EXCEPTION;                                             -- excepcion propia para parametros invalidos
        e_regla    EXCEPTION;                                             -- excepcion propia para una regla de negocio incumplida
        v_actual   estado_pedido.nombre_estado%TYPE;                      -- variable local actual (estado_pedido.nombre_estado%TYPE)
    BEGIN                                                                 -- inicia la logica del procedimiento
        IF p_id_estado IS NULL OR p_nombre IS NULL OR TRIM(p_nombre) IS NULL THEN  -- si falta algun dato obligatorio
            RAISE e_invalido;                                             -- salta al manejador de e_invalido (parametros invalidos)
        END IF;                                                           -- fin del IF

        SELECT nombre_estado                                              -- consulta columnas: nombre_estado
          INTO v_actual                                                   -- guarda el resultado en v_actual
          FROM estado_pedido                                              -- de la tabla estado_pedido
         WHERE id_estado = p_id_estado;                                   -- solo las filas donde id_estado = p_id_estado

        IF v_actual IN ('Pendiente', 'Pagado', 'En preparacion', 'Enviado', 'Entregado', 'Cancelado') THEN  -- comprueba: v_actual IN ('Pendiente', 'Pagado', 'En preparacion'...
            RAISE e_regla;                                                -- salta al manejador de e_regla (una regla de negocio incumplida)
        END IF;                                                           -- fin del IF

        UPDATE estado_pedido                                              -- actualiza la tabla estado_pedido
           SET nombre_estado = TRIM(p_nombre)                             -- nuevo valor de nombre_estado
         WHERE id_estado = p_id_estado;                                   -- solo las filas donde id_estado = p_id_estado

        COMMIT;                                                           -- guarda los cambios de forma permanente
    EXCEPTION                                                             -- si algo falla, el control pasa a este manejador de errores
        WHEN e_invalido THEN                                              -- si ocurre: parametros invalidos
            ROLLBACK;                                                     -- deshace los cambios para no dejar datos a medias
            RAISE_APPLICATION_ERROR(-20005, 'sp_actualizar_estado_pedido: id y nombre son obligatorios.');  -- informa el error -20005: parametros invalidos
        WHEN e_regla THEN                                                 -- si ocurre: una regla de negocio incumplida
            ROLLBACK;                                                     -- deshace los cambios para no dejar datos a medias
            RAISE_APPLICATION_ERROR(-20006, 'sp_actualizar_estado_pedido: los estados base no se pueden renombrar.');  -- informa el error -20006: no se cumple una regla de negocio
        WHEN NO_DATA_FOUND THEN                                           -- si ocurre: el registro buscado no existe
            ROLLBACK;                                                     -- deshace los cambios para no dejar datos a medias
            RAISE_APPLICATION_ERROR(-20002, 'sp_actualizar_estado_pedido: el estado no existe.');  -- informa el error -20002: el registro no existe
        WHEN DUP_VAL_ON_INDEX THEN                                        -- si ocurre: ya existe un registro con ese valor unico
            ROLLBACK;                                                     -- deshace los cambios para no dejar datos a medias
            RAISE_APPLICATION_ERROR(-20001, 'sp_actualizar_estado_pedido: ya existe un estado con ese nombre.');  -- informa el error -20001: duplicado: ya existe un registro con ese valor
        WHEN OTHERS THEN                                                  -- si ocurre: cualquier otro error inesperado
            ROLLBACK;                                                     -- deshace los cambios para no dejar datos a medias
            RAISE_APPLICATION_ERROR(-20999, 'sp_actualizar_estado_pedido: ' || SQLERRM);  -- informa el error -20999: error inesperado
    END sp_actualizar_estado_pedido;                                      -- fin del procedimiento

    -- Elimina un estado (no los base ni uno con pedidos).
    PROCEDURE sp_eliminar_estado_pedido (                                 -- procedimiento sp_eliminar_estado_pedido del paquete (recibe parametros)
        p_id_estado IN NUMBER                                             -- parametro de entrada: id estado
    )                                                                     -- fin de los parametros
    AS                                                                    -- empieza la zona de declaraciones
        e_invalido EXCEPTION;                                             -- excepcion propia para parametros invalidos
        e_regla    EXCEPTION;                                             -- excepcion propia para una regla de negocio incumplida
        e_hijos    EXCEPTION;                                             -- excepcion propia para registros hijos asociados
        PRAGMA EXCEPTION_INIT(e_hijos, -2292);                            -- liga ORA-02292 (existen registros hijos) con e_hijos
        v_actual   estado_pedido.nombre_estado%TYPE;                      -- variable local actual (estado_pedido.nombre_estado%TYPE)
    BEGIN                                                                 -- inicia la logica del procedimiento
        IF p_id_estado IS NULL THEN                                       -- si falta algun dato obligatorio
            RAISE e_invalido;                                             -- salta al manejador de e_invalido (parametros invalidos)
        END IF;                                                           -- fin del IF

        SELECT nombre_estado                                              -- consulta columnas: nombre_estado
          INTO v_actual                                                   -- guarda el resultado en v_actual
          FROM estado_pedido                                              -- de la tabla estado_pedido
         WHERE id_estado = p_id_estado;                                   -- solo las filas donde id_estado = p_id_estado

        IF v_actual IN ('Pendiente', 'Pagado', 'En preparacion', 'Enviado', 'Entregado', 'Cancelado') THEN  -- comprueba: v_actual IN ('Pendiente', 'Pagado', 'En preparacion'...
            RAISE e_regla;                                                -- salta al manejador de e_regla (una regla de negocio incumplida)
        END IF;                                                           -- fin del IF

        DELETE FROM estado_pedido WHERE id_estado = p_id_estado;          -- borra de la tabla estado_pedido solo la fila indicada

        COMMIT;                                                           -- guarda los cambios de forma permanente
    EXCEPTION                                                             -- si algo falla, el control pasa a este manejador de errores
        WHEN e_invalido THEN                                              -- si ocurre: parametros invalidos
            ROLLBACK;                                                     -- deshace los cambios para no dejar datos a medias
            RAISE_APPLICATION_ERROR(-20005, 'sp_eliminar_estado_pedido: el id es obligatorio.');  -- informa el error -20005: parametros invalidos
        WHEN e_regla THEN                                                 -- si ocurre: una regla de negocio incumplida
            ROLLBACK;                                                     -- deshace los cambios para no dejar datos a medias
            RAISE_APPLICATION_ERROR(-20006, 'sp_eliminar_estado_pedido: los estados base no se pueden eliminar.');  -- informa el error -20006: no se cumple una regla de negocio
        WHEN NO_DATA_FOUND THEN                                           -- si ocurre: el registro buscado no existe
            ROLLBACK;                                                     -- deshace los cambios para no dejar datos a medias
            RAISE_APPLICATION_ERROR(-20002, 'sp_eliminar_estado_pedido: el estado no existe.');  -- informa el error -20002: el registro no existe
        WHEN e_hijos THEN                                                 -- si ocurre: registros hijos asociados
            ROLLBACK;                                                     -- deshace los cambios para no dejar datos a medias
            RAISE_APPLICATION_ERROR(-20003, 'sp_eliminar_estado_pedido: hay pedidos con ese estado.');  -- informa el error -20003: tiene registros dependientes (hijos)
        WHEN OTHERS THEN                                                  -- si ocurre: cualquier otro error inesperado
            ROLLBACK;                                                     -- deshace los cambios para no dejar datos a medias
            RAISE_APPLICATION_ERROR(-20999, 'sp_eliminar_estado_pedido: ' || SQLERRM);  -- informa el error -20999: error inesperado
    END sp_eliminar_estado_pedido;                                        -- fin del procedimiento

    -- Lista los estados de pedido (SYS_REFCURSOR).
    PROCEDURE sp_listar_estados_pedido (                                  -- procedimiento sp_listar_estados_pedido del paquete (recibe parametros)
        p_cursor OUT SYS_REFCURSOR                                        -- cursor de salida con el resultado (lo lee quien llama)
    )                                                                     -- fin de los parametros
    AS                                                                    -- empieza la zona de declaraciones
    BEGIN                                                                 -- inicia la logica del procedimiento
        OPEN p_cursor FOR                                                 -- abre el cursor de salida con la consulta de abajo
            SELECT id_estado, nombre_estado                               -- consulta columnas: id_estado, nombre_estado
              FROM estado_pedido                                          -- de la tabla estado_pedido
             ORDER BY id_estado;                                          -- ordena por id_estado
    END sp_listar_estados_pedido;                                         -- fin del procedimiento
END pkg_estado_pedido;  -- fin del cuerpo del paquete
/

-- ----------------------------------------------------------------------------------------------------
-- PAQUETE PKG_PEDIDO: CRUD de la tabla pedido
-- ----------------------------------------------------------------------------------------------------
CREATE OR REPLACE PACKAGE pkg_pedido AS  -- especificacion del paquete pkg_pedido: lo que se puede llamar desde afuera

    -- Crea un pedido Pendiente con monto 0; la direccion debe ser del usuario.
    PROCEDURE sp_insertar_pedido (                                        -- declara el procedimiento sp_insertar_pedido
        p_id_usuario   IN  NUMBER,                                        -- parametro de entrada: id usuario
        p_id_direccion IN  NUMBER,                                        -- parametro de entrada: id direccion
        p_id_pedido    OUT NUMBER                                         -- parametro de salida: id pedido
    );                                                                    -- fin de los parametros

    -- Datos de un pedido por id (ORA-20002 si no existe).
    PROCEDURE sp_obtener_pedido (                                         -- declara el procedimiento sp_obtener_pedido
        p_id_pedido     IN  NUMBER,                                       -- parametro de entrada: id pedido
        p_id_usuario    OUT pedido.id_usuario%TYPE,                       -- parametro de salida: id usuario
        p_id_estado     OUT pedido.id_estado%TYPE,                        -- parametro de salida: id estado
        p_nombre_estado OUT estado_pedido.nombre_estado%TYPE,             -- parametro de salida: nombre estado
        p_id_direccion  OUT pedido.id_direccion%TYPE,                     -- parametro de salida: id direccion
        p_fecha_pedido  OUT pedido.fecha_pedido%TYPE,                     -- parametro de salida: fecha pedido
        p_monto_total   OUT pedido.monto_total%TYPE                       -- parametro de salida: monto total
    );                                                                    -- fin de los parametros

    -- Lista todos los pedidos, los mas recientes primero (administrador).
    PROCEDURE sp_listar_pedidos (                                         -- declara el procedimiento sp_listar_pedidos
        p_cursor OUT SYS_REFCURSOR                                        -- cursor de salida con el resultado (lo lee quien llama)
    );                                                                    -- fin de los parametros

    -- Lista los pedidos de un cliente.
    PROCEDURE sp_listar_pedidos_usuario (                                 -- declara el procedimiento sp_listar_pedidos_usuario
        p_id_usuario IN  NUMBER,                                          -- parametro de entrada: id usuario
        p_cursor     OUT SYS_REFCURSOR                                    -- cursor de salida con el resultado (lo lee quien llama)
    );                                                                    -- fin de los parametros

    -- Lista los pedidos de un estado (filtro del administrador).
    PROCEDURE sp_listar_pedidos_estado (                                  -- declara el procedimiento sp_listar_pedidos_estado
        p_id_estado IN  NUMBER,                                           -- parametro de entrada: id estado
        p_cursor    OUT SYS_REFCURSOR                                     -- cursor de salida con el resultado (lo lee quien llama)
    );                                                                    -- fin de los parametros

    -- Cambia el estado segun el flujo; al pagar genera la factura (sp_factura_generar).
    PROCEDURE sp_cambiar_estado_pedido (                                  -- declara el procedimiento sp_cambiar_estado_pedido
        p_id_pedido  IN  NUMBER,                                          -- parametro de entrada: id pedido
        p_id_estado  IN  NUMBER,                                          -- parametro de entrada: id estado
        p_id_factura OUT NUMBER                                           -- parametro de salida: id factura
    );                                                                    -- fin de los parametros

    -- El cliente cancela su propio pedido (solo Pendiente o Pagado).
    PROCEDURE sp_cancelar_pedido (                                        -- declara el procedimiento sp_cancelar_pedido
        p_id_pedido  IN NUMBER,                                           -- parametro de entrada: id pedido
        p_id_usuario IN NUMBER                                            -- parametro de entrada: id usuario
    );                                                                    -- fin de los parametros

    -- Elimina un pedido Pendiente o Cancelado con sus lineas (falla si tiene factura).
    PROCEDURE sp_eliminar_pedido (                                        -- declara el procedimiento sp_eliminar_pedido
        p_id_pedido IN NUMBER                                             -- parametro de entrada: id pedido
    );                                                                    -- fin de los parametros
END pkg_pedido;  -- fin de la especificacion
/

CREATE OR REPLACE PACKAGE BODY pkg_pedido AS  -- cuerpo del paquete pkg_pedido: el codigo de cada procedimiento/funcion

    -- Crea un pedido Pendiente con monto 0; la direccion debe ser del usuario.
    PROCEDURE sp_insertar_pedido (                                        -- procedimiento sp_insertar_pedido del paquete (recibe parametros)
        p_id_usuario   IN  NUMBER,                                        -- parametro de entrada: id usuario
        p_id_direccion IN  NUMBER,                                        -- parametro de entrada: id direccion
        p_id_pedido    OUT NUMBER                                         -- parametro de salida: id pedido
    )                                                                     -- fin de los parametros
    AS                                                                    -- empieza la zona de declaraciones
        e_invalido  EXCEPTION;                                            -- excepcion propia para parametros invalidos
        e_no_existe EXCEPTION;                                            -- excepcion propia para un caso especial
        e_regla     EXCEPTION;                                            -- excepcion propia para una regla de negocio incumplida
        v_msg       VARCHAR2(200);                                        -- variable: texto del mensaje de error, se arma segun el caso
        v_cuenta    NUMBER;                                               -- variable local cuenta (NUMBER)
        v_id_estado estado_pedido.id_estado%TYPE;                         -- variable local id estado (estado_pedido.id_estado%TYPE)
    BEGIN                                                                 -- inicia la logica del procedimiento
        IF p_id_usuario IS NULL OR p_id_direccion IS NULL THEN            -- si falta algun dato obligatorio
            v_msg := 'usuario y direccion son obligatorios.';             -- guarda en v_msg: 'usuario y direccion son obligatori...
            RAISE e_invalido;                                             -- salta al manejador de e_invalido (parametros invalidos)
        END IF;                                                           -- fin del IF

        SELECT COUNT(*) INTO v_cuenta FROM usuario WHERE id_usuario = p_id_usuario;  -- cuenta los registros y guarda el resultado en v_cuenta (tabla usuario)
        IF v_cuenta = 0 THEN                                              -- comprueba: v_cuenta = 0
            v_msg := 'el usuario no existe.';                             -- guarda en v_msg: 'el usuario no existe.'
            RAISE e_no_existe;                                            -- salta al manejador de e_no_existe (caso especial)
        END IF;                                                           -- fin del IF

        -- La direccion tiene que pertenecer al comprador
        IF pkg_funciones_compra.fn_direccion_es_de_usuario(p_id_direccion, p_id_usuario) = 0 THEN  -- comprueba: pkg_funciones_compra.fn_direccion_es_de_usuario(p_id...
            v_msg := 'la direccion no existe o no pertenece al usuario.'; -- guarda en v_msg: 'la direccion no existe o no perten...
            RAISE e_regla;                                                -- salta al manejador de e_regla (una regla de negocio incumplida)
        END IF;                                                           -- fin del IF

        v_id_estado := pkg_funciones_compra.fn_estado_id('Pendiente');    -- guarda en v_id_estado: pkg_funciones_compra.fn_estado_id('...
        IF v_id_estado IS NULL THEN                                       -- comprueba: v_id_estado IS NULL
            v_msg := 'no existe el estado Pendiente.';                    -- guarda en v_msg: 'no existe el estado Pendiente.'
            RAISE e_no_existe;                                            -- salta al manejador de e_no_existe (caso especial)
        END IF;                                                           -- fin del IF

        SELECT seq_pedido.NEXTVAL INTO p_id_pedido FROM dual;             -- pide el siguiente numero de la secuencia seq_pedido (nuevo id) y guarda el resultado en p_id_pedido

        INSERT INTO pedido (id_pedido, id_usuario, id_estado, id_direccion, fecha_pedido, monto_total)  -- inserta un registro en la tabla pedido
        VALUES (p_id_pedido, p_id_usuario, v_id_estado, p_id_direccion, SYSDATE, 0);  -- valores que se guardan

        COMMIT;                                                           -- guarda los cambios de forma permanente
    EXCEPTION                                                             -- si algo falla, el control pasa a este manejador de errores
        WHEN e_invalido THEN                                              -- si ocurre: parametros invalidos
            ROLLBACK;                                                     -- deshace los cambios para no dejar datos a medias
            RAISE_APPLICATION_ERROR(-20005, 'sp_insertar_pedido: ' || v_msg);  -- informa el error -20005: parametros invalidos
        WHEN e_no_existe THEN                                             -- si ocurre: e_no_existe
            ROLLBACK;                                                     -- deshace los cambios para no dejar datos a medias
            RAISE_APPLICATION_ERROR(-20002, 'sp_insertar_pedido: ' || v_msg);  -- informa el error -20002: el registro no existe
        WHEN e_regla THEN                                                 -- si ocurre: una regla de negocio incumplida
            ROLLBACK;                                                     -- deshace los cambios para no dejar datos a medias
            RAISE_APPLICATION_ERROR(-20006, 'sp_insertar_pedido: ' || v_msg);  -- informa el error -20006: no se cumple una regla de negocio
        WHEN OTHERS THEN                                                  -- si ocurre: cualquier otro error inesperado
            ROLLBACK;                                                     -- deshace los cambios para no dejar datos a medias
            RAISE_APPLICATION_ERROR(-20999, 'sp_insertar_pedido: ' || SQLERRM);  -- informa el error -20999: error inesperado
    END sp_insertar_pedido;                                               -- fin del procedimiento

    -- Datos de un pedido por id (ORA-20002 si no existe).
    PROCEDURE sp_obtener_pedido (                                         -- procedimiento sp_obtener_pedido del paquete (recibe parametros)
        p_id_pedido     IN  NUMBER,                                       -- parametro de entrada: id pedido
        p_id_usuario    OUT pedido.id_usuario%TYPE,                       -- parametro de salida: id usuario
        p_id_estado     OUT pedido.id_estado%TYPE,                        -- parametro de salida: id estado
        p_nombre_estado OUT estado_pedido.nombre_estado%TYPE,             -- parametro de salida: nombre estado
        p_id_direccion  OUT pedido.id_direccion%TYPE,                     -- parametro de salida: id direccion
        p_fecha_pedido  OUT pedido.fecha_pedido%TYPE,                     -- parametro de salida: fecha pedido
        p_monto_total   OUT pedido.monto_total%TYPE                       -- parametro de salida: monto total
    )                                                                     -- fin de los parametros
    AS                                                                    -- empieza la zona de declaraciones
    BEGIN                                                                 -- inicia la logica del procedimiento
        SELECT pe.id_usuario, pe.id_estado, es.nombre_estado, pe.id_direccion, pe.fecha_pedido, pe.monto_total  -- consulta columnas: id_usuario, id_estado, nombre_estado, id_direccio...
          INTO p_id_usuario, p_id_estado, p_nombre_estado, p_id_direccion, p_fecha_pedido, p_monto_total  -- guarda el resultado en p_id_usuario, p_id_estado, p_nombre_e...
          FROM pedido        pe                                           -- de la tabla pedido (alias pe)
          JOIN estado_pedido es ON es.id_estado = pe.id_estado            -- une con la tabla estado_pedido para traer sus datos
         WHERE pe.id_pedido = p_id_pedido;                                -- solo las filas donde pe.id_pedido = p_id_pedido
    EXCEPTION                                                             -- si algo falla, el control pasa a este manejador de errores
        WHEN NO_DATA_FOUND THEN                                           -- si ocurre: el registro buscado no existe
            RAISE_APPLICATION_ERROR(-20002, 'sp_obtener_pedido: el pedido no existe.');  -- informa el error -20002: el registro no existe
        WHEN OTHERS THEN                                                  -- si ocurre: cualquier otro error inesperado
            RAISE_APPLICATION_ERROR(-20999, 'sp_obtener_pedido: ' || SQLERRM);  -- informa el error -20999: error inesperado
    END sp_obtener_pedido;                                                -- fin del procedimiento

    -- Lista todos los pedidos, los mas recientes primero (administrador).
    PROCEDURE sp_listar_pedidos (                                         -- procedimiento sp_listar_pedidos del paquete (recibe parametros)
        p_cursor OUT SYS_REFCURSOR                                        -- cursor de salida con el resultado (lo lee quien llama)
    )                                                                     -- fin de los parametros
    AS                                                                    -- empieza la zona de declaraciones
    BEGIN                                                                 -- inicia la logica del procedimiento
        OPEN p_cursor FOR                                                 -- abre el cursor de salida con la consulta de abajo
            SELECT id_pedido, id_usuario, nombre_usuario, correo, id_estado, nombre_estado,  -- consulta columnas: id_pedido, id_usuario, nombre_usuario, correo, id...
                   id_direccion, provincia, canton, distrito, fecha_pedido, monto_total, cantidad_lineas  -- columnas: id_direccion, provincia, canton, distrito, fecha_...
              FROM v_pedidos_resumen                                      -- de la tabla v_pedidos_resumen
             ORDER BY fecha_pedido DESC, id_pedido DESC;                  -- ordena por fecha_pedido DESC, id_pedido DESC
    END sp_listar_pedidos;                                                -- fin del procedimiento

    -- Lista los pedidos de un cliente.
    PROCEDURE sp_listar_pedidos_usuario (                                 -- procedimiento sp_listar_pedidos_usuario del paquete (recibe parametros)
        p_id_usuario IN  NUMBER,                                          -- parametro de entrada: id usuario
        p_cursor     OUT SYS_REFCURSOR                                    -- cursor de salida con el resultado (lo lee quien llama)
    )                                                                     -- fin de los parametros
    AS                                                                    -- empieza la zona de declaraciones
    BEGIN                                                                 -- inicia la logica del procedimiento
        OPEN p_cursor FOR                                                 -- abre el cursor de salida con la consulta de abajo
            SELECT id_pedido, id_usuario, nombre_usuario, correo, id_estado, nombre_estado,  -- consulta columnas: id_pedido, id_usuario, nombre_usuario, correo, id...
                   id_direccion, provincia, canton, distrito, fecha_pedido, monto_total, cantidad_lineas  -- columnas: id_direccion, provincia, canton, distrito, fecha_...
              FROM v_pedidos_resumen                                      -- de la tabla v_pedidos_resumen
             WHERE id_usuario = p_id_usuario                              -- solo las filas donde id_usuario = p_id_usuario
             ORDER BY fecha_pedido DESC, id_pedido DESC;                  -- ordena por fecha_pedido DESC, id_pedido DESC
    END sp_listar_pedidos_usuario;                                        -- fin del procedimiento

    -- Lista los pedidos de un estado (filtro del administrador).
    PROCEDURE sp_listar_pedidos_estado (                                  -- procedimiento sp_listar_pedidos_estado del paquete (recibe parametros)
        p_id_estado IN  NUMBER,                                           -- parametro de entrada: id estado
        p_cursor    OUT SYS_REFCURSOR                                     -- cursor de salida con el resultado (lo lee quien llama)
    )                                                                     -- fin de los parametros
    AS                                                                    -- empieza la zona de declaraciones
    BEGIN                                                                 -- inicia la logica del procedimiento
        OPEN p_cursor FOR                                                 -- abre el cursor de salida con la consulta de abajo
            SELECT id_pedido, id_usuario, nombre_usuario, correo, id_estado, nombre_estado,  -- consulta columnas: id_pedido, id_usuario, nombre_usuario, correo, id...
                   id_direccion, provincia, canton, distrito, fecha_pedido, monto_total, cantidad_lineas  -- columnas: id_direccion, provincia, canton, distrito, fecha_...
              FROM v_pedidos_resumen                                      -- de la tabla v_pedidos_resumen
             WHERE id_estado = p_id_estado                                -- solo las filas donde id_estado = p_id_estado
             ORDER BY fecha_pedido DESC, id_pedido DESC;                  -- ordena por fecha_pedido DESC, id_pedido DESC
    END sp_listar_pedidos_estado;                                         -- fin del procedimiento

    -- Cambia el estado segun el flujo; al pagar genera la factura (sp_factura_generar).
    PROCEDURE sp_cambiar_estado_pedido (                                  -- procedimiento sp_cambiar_estado_pedido del paquete (recibe parametros)
        p_id_pedido  IN  NUMBER,                                          -- parametro de entrada: id pedido
        p_id_estado  IN  NUMBER,                                          -- parametro de entrada: id estado
        p_id_factura OUT NUMBER                                           -- parametro de salida: id factura
    )                                                                     -- fin de los parametros
    AS                                                                    -- empieza la zona de declaraciones
        e_invalido EXCEPTION;                                             -- excepcion propia para parametros invalidos
        e_regla    EXCEPTION;                                             -- excepcion propia para una regla de negocio incumplida
        v_msg      VARCHAR2(200);                                         -- variable: texto del mensaje de error, se arma segun el caso
        v_actual   estado_pedido.nombre_estado%TYPE;                      -- variable local actual (estado_pedido.nombre_estado%TYPE)
        v_nuevo    estado_pedido.nombre_estado%TYPE;                      -- variable local nuevo (estado_pedido.nombre_estado%TYPE)
    BEGIN                                                                 -- inicia la logica del procedimiento
        p_id_factura := NULL;                                             -- guarda en p_id_factura: NULL

        IF p_id_pedido IS NULL OR p_id_estado IS NULL THEN                -- si falta algun dato obligatorio
            RAISE e_invalido;                                             -- salta al manejador de e_invalido (parametros invalidos)
        END IF;                                                           -- fin del IF

        v_msg := 'el pedido no existe.';                                  -- guarda en v_msg: 'el pedido no existe.'
        SELECT es.nombre_estado                                           -- consulta columnas: nombre_estado
          INTO v_actual                                                   -- guarda el resultado en v_actual
          FROM pedido        pe                                           -- de la tabla pedido (alias pe)
          JOIN estado_pedido es ON es.id_estado = pe.id_estado            -- une con la tabla estado_pedido para traer sus datos
         WHERE pe.id_pedido = p_id_pedido;                                -- solo las filas donde pe.id_pedido = p_id_pedido

        v_msg := 'el estado nuevo no existe.';                            -- guarda en v_msg: 'el estado nuevo no existe.'
        SELECT nombre_estado                                              -- consulta columnas: nombre_estado
          INTO v_nuevo                                                    -- guarda el resultado en v_nuevo
          FROM estado_pedido                                              -- de la tabla estado_pedido
         WHERE id_estado = p_id_estado;                                   -- solo las filas donde id_estado = p_id_estado

        IF pkg_funciones_compra.fn_transicion_valida(v_actual, v_nuevo) = 0 THEN  -- comprueba: pkg_funciones_compra.fn_transicion_valida(v_actual,...
            v_msg := 'no se puede pasar de ' || v_actual || ' a ' || v_nuevo || '.';  -- guarda en v_msg: 'no se puede pasar de ' || v_actual...
            RAISE e_regla;                                                -- salta al manejador de e_regla (una regla de negocio incumplida)
        END IF;                                                           -- fin del IF

        IF v_nuevo = 'Pagado' AND pkg_funciones_compra.fn_total_pedido(p_id_pedido) = 0 THEN  -- comprueba: v_nuevo = 'Pagado' AND pkg_funciones_compra.fn_total...
            v_msg := 'un pedido sin productos no se puede pagar.';        -- guarda en v_msg: 'un pedido sin productos no se pued...
            RAISE e_regla;                                                -- salta al manejador de e_regla (una regla de negocio incumplida)
        END IF;                                                           -- fin del IF

        UPDATE pedido                                                     -- actualiza la tabla pedido
           SET id_estado = p_id_estado                                    -- nuevo valor de id_estado
         WHERE id_pedido = p_id_pedido;                                   -- solo las filas donde id_pedido = p_id_pedido

        COMMIT;                                                           -- guarda los cambios de forma permanente

        -- Pagar el pedido emite la factura (procedimiento del modulo Usuarios)
        IF v_nuevo = 'Pagado' THEN                                        -- comprueba: v_nuevo = 'Pagado'
            pkg_factura.sp_factura_generar(p_id_pedido, p_id_factura);    -- llama a pkg_factura.sp_factura_generar
        END IF;                                                           -- fin del IF
    EXCEPTION                                                             -- si algo falla, el control pasa a este manejador de errores
        WHEN e_invalido THEN                                              -- si ocurre: parametros invalidos
            ROLLBACK;                                                     -- deshace los cambios para no dejar datos a medias
            RAISE_APPLICATION_ERROR(-20005, 'sp_cambiar_estado_pedido: pedido y estado son obligatorios.');  -- informa el error -20005: parametros invalidos
        WHEN e_regla THEN                                                 -- si ocurre: una regla de negocio incumplida
            ROLLBACK;                                                     -- deshace los cambios para no dejar datos a medias
            RAISE_APPLICATION_ERROR(-20006, 'sp_cambiar_estado_pedido: ' || v_msg);  -- informa el error -20006: no se cumple una regla de negocio
        WHEN NO_DATA_FOUND THEN                                           -- si ocurre: el registro buscado no existe
            ROLLBACK;                                                     -- deshace los cambios para no dejar datos a medias
            RAISE_APPLICATION_ERROR(-20002, 'sp_cambiar_estado_pedido: ' || v_msg);  -- informa el error -20002: el registro no existe
        WHEN OTHERS THEN                                                  -- si ocurre: cualquier otro error inesperado
            ROLLBACK;                                                     -- deshace los cambios para no dejar datos a medias
            RAISE_APPLICATION_ERROR(-20999, 'sp_cambiar_estado_pedido: ' || SQLERRM);  -- informa el error -20999: error inesperado
    END sp_cambiar_estado_pedido;                                         -- fin del procedimiento

    -- El cliente cancela su propio pedido (solo Pendiente o Pagado).
    PROCEDURE sp_cancelar_pedido (                                        -- procedimiento sp_cancelar_pedido del paquete (recibe parametros)
        p_id_pedido  IN NUMBER,                                           -- parametro de entrada: id pedido
        p_id_usuario IN NUMBER                                            -- parametro de entrada: id usuario
    )                                                                     -- fin de los parametros
    AS                                                                    -- empieza la zona de declaraciones
        e_invalido EXCEPTION;                                             -- excepcion propia para parametros invalidos
        e_regla    EXCEPTION;                                             -- excepcion propia para una regla de negocio incumplida
        v_msg      VARCHAR2(200);                                         -- variable: texto del mensaje de error, se arma segun el caso
        v_duenio   pedido.id_usuario%TYPE;                                -- variable local duenio (pedido.id_usuario%TYPE)
        v_actual   estado_pedido.nombre_estado%TYPE;                      -- variable local actual (estado_pedido.nombre_estado%TYPE)
    BEGIN                                                                 -- inicia la logica del procedimiento
        IF p_id_pedido IS NULL OR p_id_usuario IS NULL THEN               -- si falta algun dato obligatorio
            RAISE e_invalido;                                             -- salta al manejador de e_invalido (parametros invalidos)
        END IF;                                                           -- fin del IF

        SELECT pe.id_usuario, es.nombre_estado                            -- consulta columnas: id_usuario, nombre_estado
          INTO v_duenio, v_actual                                         -- guarda el resultado en v_duenio, v_actual
          FROM pedido        pe                                           -- de la tabla pedido (alias pe)
          JOIN estado_pedido es ON es.id_estado = pe.id_estado            -- une con la tabla estado_pedido para traer sus datos
         WHERE pe.id_pedido = p_id_pedido;                                -- solo las filas donde pe.id_pedido = p_id_pedido

        IF v_duenio <> p_id_usuario THEN                                  -- comprueba: v_duenio <> p_id_usuario
            v_msg := 'el pedido no pertenece al usuario.';                -- guarda en v_msg: 'el pedido no pertenece al usuario.'
            RAISE e_regla;                                                -- salta al manejador de e_regla (una regla de negocio incumplida)
        END IF;                                                           -- fin del IF

        IF pkg_funciones_compra.fn_transicion_valida(v_actual, 'Cancelado') = 0 THEN  -- comprueba: pkg_funciones_compra.fn_transicion_valida(v_actual,...
            v_msg := 'un pedido ' || v_actual || ' ya no se puede cancelar.';  -- guarda en v_msg: 'un pedido ' || v_actual || ' ya no...
            RAISE e_regla;                                                -- salta al manejador de e_regla (una regla de negocio incumplida)
        END IF;                                                           -- fin del IF

        UPDATE pedido                                                     -- actualiza la tabla pedido
           SET id_estado = pkg_funciones_compra.fn_estado_id('Cancelado') -- nuevo valor de id_estado
         WHERE id_pedido = p_id_pedido;                                   -- solo las filas donde id_pedido = p_id_pedido

        COMMIT;                                                           -- guarda los cambios de forma permanente
    EXCEPTION                                                             -- si algo falla, el control pasa a este manejador de errores
        WHEN e_invalido THEN                                              -- si ocurre: parametros invalidos
            ROLLBACK;                                                     -- deshace los cambios para no dejar datos a medias
            RAISE_APPLICATION_ERROR(-20005, 'sp_cancelar_pedido: pedido y usuario son obligatorios.');  -- informa el error -20005: parametros invalidos
        WHEN e_regla THEN                                                 -- si ocurre: una regla de negocio incumplida
            ROLLBACK;                                                     -- deshace los cambios para no dejar datos a medias
            RAISE_APPLICATION_ERROR(-20006, 'sp_cancelar_pedido: ' || v_msg);  -- informa el error -20006: no se cumple una regla de negocio
        WHEN NO_DATA_FOUND THEN                                           -- si ocurre: el registro buscado no existe
            ROLLBACK;                                                     -- deshace los cambios para no dejar datos a medias
            RAISE_APPLICATION_ERROR(-20002, 'sp_cancelar_pedido: el pedido no existe.');  -- informa el error -20002: el registro no existe
        WHEN OTHERS THEN                                                  -- si ocurre: cualquier otro error inesperado
            ROLLBACK;                                                     -- deshace los cambios para no dejar datos a medias
            RAISE_APPLICATION_ERROR(-20999, 'sp_cancelar_pedido: ' || SQLERRM);  -- informa el error -20999: error inesperado
    END sp_cancelar_pedido;                                               -- fin del procedimiento

    -- Elimina un pedido Pendiente o Cancelado con sus lineas (falla si tiene factura).
    PROCEDURE sp_eliminar_pedido (                                        -- procedimiento sp_eliminar_pedido del paquete (recibe parametros)
        p_id_pedido IN NUMBER                                             -- parametro de entrada: id pedido
    )                                                                     -- fin de los parametros
    AS                                                                    -- empieza la zona de declaraciones
        e_invalido EXCEPTION;                                             -- excepcion propia para parametros invalidos
        e_regla    EXCEPTION;                                             -- excepcion propia para una regla de negocio incumplida
        e_hijos    EXCEPTION;                                             -- excepcion propia para registros hijos asociados
        PRAGMA EXCEPTION_INIT(e_hijos, -2292);                            -- liga ORA-02292 (existen registros hijos) con e_hijos
        v_actual   estado_pedido.nombre_estado%TYPE;                      -- variable local actual (estado_pedido.nombre_estado%TYPE)
    BEGIN                                                                 -- inicia la logica del procedimiento
        IF p_id_pedido IS NULL THEN                                       -- si falta algun dato obligatorio
            RAISE e_invalido;                                             -- salta al manejador de e_invalido (parametros invalidos)
        END IF;                                                           -- fin del IF

        SELECT es.nombre_estado                                           -- consulta columnas: nombre_estado
          INTO v_actual                                                   -- guarda el resultado en v_actual
          FROM pedido        pe                                           -- de la tabla pedido (alias pe)
          JOIN estado_pedido es ON es.id_estado = pe.id_estado            -- une con la tabla estado_pedido para traer sus datos
         WHERE pe.id_pedido = p_id_pedido;                                -- solo las filas donde pe.id_pedido = p_id_pedido

        IF v_actual NOT IN ('Pendiente', 'Cancelado') THEN                -- comprueba: v_actual NOT IN ('Pendiente', 'Cancelado')
            RAISE e_regla;                                                -- salta al manejador de e_regla (una regla de negocio incumplida)
        END IF;                                                           -- fin del IF

        DELETE FROM detalle_pedido WHERE id_pedido = p_id_pedido;         -- borra de la tabla detalle_pedido solo la fila indicada
        DELETE FROM pedido         WHERE id_pedido = p_id_pedido;         -- borra de la tabla pedido solo la fila indicada

        COMMIT;                                                           -- guarda los cambios de forma permanente
    EXCEPTION                                                             -- si algo falla, el control pasa a este manejador de errores
        WHEN e_invalido THEN                                              -- si ocurre: parametros invalidos
            ROLLBACK;                                                     -- deshace los cambios para no dejar datos a medias
            RAISE_APPLICATION_ERROR(-20005, 'sp_eliminar_pedido: el id es obligatorio.');  -- informa el error -20005: parametros invalidos
        WHEN e_regla THEN                                                 -- si ocurre: una regla de negocio incumplida
            ROLLBACK;                                                     -- deshace los cambios para no dejar datos a medias
            RAISE_APPLICATION_ERROR(-20006, 'sp_eliminar_pedido: solo se eliminan pedidos Pendiente o Cancelado.');  -- informa el error -20006: no se cumple una regla de negocio
        WHEN NO_DATA_FOUND THEN                                           -- si ocurre: el registro buscado no existe
            ROLLBACK;                                                     -- deshace los cambios para no dejar datos a medias
            RAISE_APPLICATION_ERROR(-20002, 'sp_eliminar_pedido: el pedido no existe.');  -- informa el error -20002: el registro no existe
        WHEN e_hijos THEN                                                 -- si ocurre: registros hijos asociados
            ROLLBACK;                                                     -- deshace los cambios para no dejar datos a medias
            RAISE_APPLICATION_ERROR(-20003, 'sp_eliminar_pedido: el pedido tiene factura.');  -- informa el error -20003: tiene registros dependientes (hijos)
        WHEN OTHERS THEN                                                  -- si ocurre: cualquier otro error inesperado
            ROLLBACK;                                                     -- deshace los cambios para no dejar datos a medias
            RAISE_APPLICATION_ERROR(-20999, 'sp_eliminar_pedido: ' || SQLERRM);  -- informa el error -20999: error inesperado
    END sp_eliminar_pedido;                                               -- fin del procedimiento
END pkg_pedido;  -- fin del cuerpo del paquete
/

-- ----------------------------------------------------------------------------------------------------
-- PAQUETE PKG_DETALLE_PEDIDO: CRUD de la tabla detalle_pedido
-- ----------------------------------------------------------------------------------------------------
CREATE OR REPLACE PACKAGE pkg_detalle_pedido AS  -- especificacion del paquete pkg_detalle_pedido: lo que se puede llamar desde afuera

    -- Agrega una linea al pedido validando la variante; el precio sale de fn_precio_final.
    PROCEDURE sp_agregar_detalle (                                        -- declara el procedimiento sp_agregar_detalle
        p_id_pedido   IN  NUMBER,                                         -- parametro de entrada: id pedido
        p_id_producto IN  NUMBER,                                         -- parametro de entrada: id producto
        p_id_tamano   IN  NUMBER,                                         -- parametro de entrada: id tamano
        p_id_material IN  NUMBER,                                         -- parametro de entrada: id material
        p_cantidad    IN  NUMBER,                                         -- parametro de entrada: cantidad
        p_texto       IN  VARCHAR2,                                       -- parametro de entrada: texto
        p_id_detalle  OUT NUMBER                                          -- parametro de salida: id detalle
    );                                                                    -- fin de los parametros

    -- Cambia cantidad y texto personalizado de una linea (solo pedidos Pendiente).
    PROCEDURE sp_actualizar_detalle (                                     -- declara el procedimiento sp_actualizar_detalle
        p_id_detalle IN NUMBER,                                           -- parametro de entrada: id detalle
        p_cantidad   IN NUMBER,                                           -- parametro de entrada: cantidad
        p_texto      IN VARCHAR2                                          -- parametro de entrada: texto
    );                                                                    -- fin de los parametros

    -- Quita una linea del pedido y recalcula el monto (solo pedidos Pendiente).
    PROCEDURE sp_eliminar_detalle (                                       -- declara el procedimiento sp_eliminar_detalle
        p_id_detalle IN NUMBER                                            -- parametro de entrada: id detalle
    );                                                                    -- fin de los parametros

    -- Lista las lineas de un pedido con nombres y subtotal.
    PROCEDURE sp_listar_detalles_pedido (                                 -- declara el procedimiento sp_listar_detalles_pedido
        p_id_pedido IN  NUMBER,                                           -- parametro de entrada: id pedido
        p_cursor    OUT SYS_REFCURSOR                                     -- cursor de salida con el resultado (lo lee quien llama)
    );                                                                    -- fin de los parametros
END pkg_detalle_pedido;  -- fin de la especificacion
/

CREATE OR REPLACE PACKAGE BODY pkg_detalle_pedido AS  -- cuerpo del paquete pkg_detalle_pedido: el codigo de cada procedimiento/funcion

    -- Agrega una linea al pedido validando la variante; el precio sale de fn_precio_final.
    PROCEDURE sp_agregar_detalle (                                        -- procedimiento sp_agregar_detalle del paquete (recibe parametros)
        p_id_pedido   IN  NUMBER,                                         -- parametro de entrada: id pedido
        p_id_producto IN  NUMBER,                                         -- parametro de entrada: id producto
        p_id_tamano   IN  NUMBER,                                         -- parametro de entrada: id tamano
        p_id_material IN  NUMBER,                                         -- parametro de entrada: id material
        p_cantidad    IN  NUMBER,                                         -- parametro de entrada: cantidad
        p_texto       IN  VARCHAR2,                                       -- parametro de entrada: texto
        p_id_detalle  OUT NUMBER                                          -- parametro de salida: id detalle
    )                                                                     -- fin de los parametros
    AS                                                                    -- empieza la zona de declaraciones
        e_invalido EXCEPTION;                                             -- excepcion propia para parametros invalidos
        e_regla    EXCEPTION;                                             -- excepcion propia para una regla de negocio incumplida
        v_msg      VARCHAR2(200);                                         -- variable: texto del mensaje de error, se arma segun el caso
        v_estado   estado_pedido.nombre_estado%TYPE;                      -- variable local estado (estado_pedido.nombre_estado%TYPE)
        v_precio   detalle_pedido.precio_unitario%TYPE;                   -- variable local precio (detalle_pedido.precio_unitario%TYPE)
    BEGIN                                                                 -- inicia la logica del procedimiento
        IF p_id_pedido IS NULL OR p_id_producto IS NULL OR p_id_tamano IS NULL  -- si falta algun dato obligatorio
           OR p_id_material IS NULL OR p_cantidad IS NULL THEN            -- continua la condicion del IF
            v_msg := 'faltan parametros obligatorios.';                   -- guarda en v_msg: 'faltan parametros obligatorios.'
            RAISE e_invalido;                                             -- salta al manejador de e_invalido (parametros invalidos)
        END IF;                                                           -- fin del IF

        IF p_cantidad <= 0 OR p_cantidad <> TRUNC(p_cantidad) OR p_cantidad > 99999 THEN  -- comprueba: p_cantidad <= 0 OR p_cantidad <> TRUNC(p_cantidad) O...
            v_msg := 'la cantidad debe ser un entero mayor a cero.';      -- guarda en v_msg: 'la cantidad debe ser un entero may...
            RAISE e_invalido;                                             -- salta al manejador de e_invalido (parametros invalidos)
        END IF;                                                           -- fin del IF

        IF pkg_funciones_compra.fn_texto_valido(p_texto) = 0 THEN         -- comprueba: pkg_funciones_compra.fn_texto_valido(p_texto) = 0
            v_msg := 'el texto personalizado no es valido (max 500, sin < > ni saltos de linea).';  -- guarda en v_msg: 'el texto personalizado no es valid...
            RAISE e_invalido;                                             -- salta al manejador de e_invalido (parametros invalidos)
        END IF;                                                           -- fin del IF

        SELECT es.nombre_estado                                           -- consulta columnas: nombre_estado
          INTO v_estado                                                   -- guarda el resultado en v_estado
          FROM pedido        pe                                           -- de la tabla pedido (alias pe)
          JOIN estado_pedido es ON es.id_estado = pe.id_estado            -- une con la tabla estado_pedido para traer sus datos
         WHERE pe.id_pedido = p_id_pedido;                                -- solo las filas donde pe.id_pedido = p_id_pedido

        IF v_estado <> 'Pendiente' THEN                                   -- comprueba: v_estado <> 'Pendiente'
            v_msg := 'solo se pueden modificar pedidos Pendiente (este esta ' || v_estado || ').';  -- guarda en v_msg: 'solo se pueden modificar pedidos P...
            RAISE e_regla;                                                -- salta al manejador de e_regla (una regla de negocio incumplida)
        END IF;                                                           -- fin del IF

        -- La combinacion producto + tamano + material debe existir en el catalogo
        IF pkg_funciones_catalogo.fn_existe_variante(p_id_producto, p_id_tamano, p_id_material) = 0 THEN  -- comprueba: pkg_funciones_catalogo.fn_existe_variante(p_id_produ...
            v_msg := 'la variante producto/tamano/material no existe en el catalogo.';  -- guarda en v_msg: 'la variante producto/tamano/materi...
            RAISE e_regla;                                                -- salta al manejador de e_regla (una regla de negocio incumplida)
        END IF;                                                           -- fin del IF

        v_precio := pkg_funciones_catalogo.fn_precio_final(p_id_producto, p_id_tamano);  -- guarda en v_precio: pkg_funciones_catalogo.fn_precio_fi...
        IF v_precio IS NULL THEN                                          -- comprueba: v_precio IS NULL
            v_msg := 'no se pudo calcular el precio de la variante.';     -- guarda en v_msg: 'no se pudo calcular el precio de l...
            RAISE e_regla;                                                -- salta al manejador de e_regla (una regla de negocio incumplida)
        END IF;                                                           -- fin del IF

        SELECT seq_detalle_pedido.NEXTVAL INTO p_id_detalle FROM dual;    -- pide el siguiente numero de la secuencia seq_detalle_pedido (nuevo id) y guarda el resultado en p_id_detalle

        INSERT INTO detalle_pedido (id_detalle, id_pedido, id_producto, id_tamano, id_material,  -- inserta un registro en la tabla detalle_pedido
                                    cantidad, precio_unitario, texto_personalizado)  -- columnas que se llenan
        VALUES (p_id_detalle, p_id_pedido, p_id_producto, p_id_tamano, p_id_material,  -- valores que se guardan
                p_cantidad, v_precio, p_texto);                           -- resto de los valores que se guardan

        UPDATE pedido                                                     -- actualiza la tabla pedido
           SET monto_total = pkg_funciones_compra.fn_total_pedido(p_id_pedido)  -- nuevo valor de monto_total
         WHERE id_pedido = p_id_pedido;                                   -- solo las filas donde id_pedido = p_id_pedido

        COMMIT;                                                           -- guarda los cambios de forma permanente
    EXCEPTION                                                             -- si algo falla, el control pasa a este manejador de errores
        WHEN e_invalido THEN                                              -- si ocurre: parametros invalidos
            ROLLBACK;                                                     -- deshace los cambios para no dejar datos a medias
            RAISE_APPLICATION_ERROR(-20005, 'sp_agregar_detalle: ' || v_msg);  -- informa el error -20005: parametros invalidos
        WHEN e_regla THEN                                                 -- si ocurre: una regla de negocio incumplida
            ROLLBACK;                                                     -- deshace los cambios para no dejar datos a medias
            RAISE_APPLICATION_ERROR(-20006, 'sp_agregar_detalle: ' || v_msg);  -- informa el error -20006: no se cumple una regla de negocio
        WHEN NO_DATA_FOUND THEN                                           -- si ocurre: el registro buscado no existe
            ROLLBACK;                                                     -- deshace los cambios para no dejar datos a medias
            RAISE_APPLICATION_ERROR(-20002, 'sp_agregar_detalle: el pedido no existe.');  -- informa el error -20002: el registro no existe
        WHEN OTHERS THEN                                                  -- si ocurre: cualquier otro error inesperado
            ROLLBACK;                                                     -- deshace los cambios para no dejar datos a medias
            RAISE_APPLICATION_ERROR(-20999, 'sp_agregar_detalle: ' || SQLERRM);  -- informa el error -20999: error inesperado
    END sp_agregar_detalle;                                               -- fin del procedimiento

    -- Cambia cantidad y texto personalizado de una linea (solo pedidos Pendiente).
    PROCEDURE sp_actualizar_detalle (                                     -- procedimiento sp_actualizar_detalle del paquete (recibe parametros)
        p_id_detalle IN NUMBER,                                           -- parametro de entrada: id detalle
        p_cantidad   IN NUMBER,                                           -- parametro de entrada: cantidad
        p_texto      IN VARCHAR2                                          -- parametro de entrada: texto
    )                                                                     -- fin de los parametros
    AS                                                                    -- empieza la zona de declaraciones
        e_invalido EXCEPTION;                                             -- excepcion propia para parametros invalidos
        e_regla    EXCEPTION;                                             -- excepcion propia para una regla de negocio incumplida
        v_msg      VARCHAR2(200);                                         -- variable: texto del mensaje de error, se arma segun el caso
        v_id_pedido detalle_pedido.id_pedido%TYPE;                        -- variable local id pedido (detalle_pedido.id_pedido%TYPE)
        v_estado    estado_pedido.nombre_estado%TYPE;                     -- variable local estado (estado_pedido.nombre_estado%TYPE)
    BEGIN                                                                 -- inicia la logica del procedimiento
        IF p_id_detalle IS NULL OR p_cantidad IS NULL THEN                -- si falta algun dato obligatorio
            v_msg := 'el detalle y la cantidad son obligatorios.';        -- guarda en v_msg: 'el detalle y la cantidad son oblig...
            RAISE e_invalido;                                             -- salta al manejador de e_invalido (parametros invalidos)
        END IF;                                                           -- fin del IF

        IF p_cantidad <= 0 OR p_cantidad <> TRUNC(p_cantidad) OR p_cantidad > 99999 THEN  -- comprueba: p_cantidad <= 0 OR p_cantidad <> TRUNC(p_cantidad) O...
            v_msg := 'la cantidad debe ser un entero mayor a cero.';      -- guarda en v_msg: 'la cantidad debe ser un entero may...
            RAISE e_invalido;                                             -- salta al manejador de e_invalido (parametros invalidos)
        END IF;                                                           -- fin del IF

        IF pkg_funciones_compra.fn_texto_valido(p_texto) = 0 THEN         -- comprueba: pkg_funciones_compra.fn_texto_valido(p_texto) = 0
            v_msg := 'el texto personalizado no es valido (max 500, sin < > ni saltos de linea).';  -- guarda en v_msg: 'el texto personalizado no es valid...
            RAISE e_invalido;                                             -- salta al manejador de e_invalido (parametros invalidos)
        END IF;                                                           -- fin del IF

        SELECT dp.id_pedido, es.nombre_estado                             -- consulta columnas: id_pedido, nombre_estado
          INTO v_id_pedido, v_estado                                      -- guarda el resultado en v_id_pedido, v_estado
          FROM detalle_pedido dp                                          -- de la tabla detalle_pedido (alias dp)
          JOIN pedido         pe ON pe.id_pedido = dp.id_pedido           -- une con la tabla pedido para traer sus datos
          JOIN estado_pedido  es ON es.id_estado = pe.id_estado           -- une con la tabla estado_pedido para traer sus datos
         WHERE dp.id_detalle = p_id_detalle;                              -- solo las filas donde dp.id_detalle = p_id_detalle

        IF v_estado <> 'Pendiente' THEN                                   -- comprueba: v_estado <> 'Pendiente'
            v_msg := 'solo se pueden modificar pedidos Pendiente (este esta ' || v_estado || ').';  -- guarda en v_msg: 'solo se pueden modificar pedidos P...
            RAISE e_regla;                                                -- salta al manejador de e_regla (una regla de negocio incumplida)
        END IF;                                                           -- fin del IF

        UPDATE detalle_pedido                                             -- actualiza la tabla detalle_pedido
           SET cantidad            = p_cantidad,                          -- nuevo valor de cantidad
               texto_personalizado = p_texto                              -- nuevo valor de texto_personalizado
         WHERE id_detalle = p_id_detalle;                                 -- solo las filas donde id_detalle = p_id_detalle

        UPDATE pedido                                                     -- actualiza la tabla pedido
           SET monto_total = pkg_funciones_compra.fn_total_pedido(v_id_pedido)  -- nuevo valor de monto_total
         WHERE id_pedido = v_id_pedido;                                   -- solo las filas donde id_pedido = v_id_pedido

        COMMIT;                                                           -- guarda los cambios de forma permanente
    EXCEPTION                                                             -- si algo falla, el control pasa a este manejador de errores
        WHEN e_invalido THEN                                              -- si ocurre: parametros invalidos
            ROLLBACK;                                                     -- deshace los cambios para no dejar datos a medias
            RAISE_APPLICATION_ERROR(-20005, 'sp_actualizar_detalle: ' || v_msg);  -- informa el error -20005: parametros invalidos
        WHEN e_regla THEN                                                 -- si ocurre: una regla de negocio incumplida
            ROLLBACK;                                                     -- deshace los cambios para no dejar datos a medias
            RAISE_APPLICATION_ERROR(-20006, 'sp_actualizar_detalle: ' || v_msg);  -- informa el error -20006: no se cumple una regla de negocio
        WHEN NO_DATA_FOUND THEN                                           -- si ocurre: el registro buscado no existe
            ROLLBACK;                                                     -- deshace los cambios para no dejar datos a medias
            RAISE_APPLICATION_ERROR(-20002, 'sp_actualizar_detalle: la linea no existe.');  -- informa el error -20002: el registro no existe
        WHEN OTHERS THEN                                                  -- si ocurre: cualquier otro error inesperado
            ROLLBACK;                                                     -- deshace los cambios para no dejar datos a medias
            RAISE_APPLICATION_ERROR(-20999, 'sp_actualizar_detalle: ' || SQLERRM);  -- informa el error -20999: error inesperado
    END sp_actualizar_detalle;                                            -- fin del procedimiento

    -- Quita una linea del pedido y recalcula el monto (solo pedidos Pendiente).
    PROCEDURE sp_eliminar_detalle (                                       -- procedimiento sp_eliminar_detalle del paquete (recibe parametros)
        p_id_detalle IN NUMBER                                            -- parametro de entrada: id detalle
    )                                                                     -- fin de los parametros
    AS                                                                    -- empieza la zona de declaraciones
        e_invalido EXCEPTION;                                             -- excepcion propia para parametros invalidos
        e_regla    EXCEPTION;                                             -- excepcion propia para una regla de negocio incumplida
        v_msg      VARCHAR2(200);                                         -- variable: texto del mensaje de error, se arma segun el caso
        v_id_pedido detalle_pedido.id_pedido%TYPE;                        -- variable local id pedido (detalle_pedido.id_pedido%TYPE)
        v_estado    estado_pedido.nombre_estado%TYPE;                     -- variable local estado (estado_pedido.nombre_estado%TYPE)
    BEGIN                                                                 -- inicia la logica del procedimiento
        IF p_id_detalle IS NULL THEN                                      -- si falta algun dato obligatorio
            RAISE e_invalido;                                             -- salta al manejador de e_invalido (parametros invalidos)
        END IF;                                                           -- fin del IF

        SELECT dp.id_pedido, es.nombre_estado                             -- consulta columnas: id_pedido, nombre_estado
          INTO v_id_pedido, v_estado                                      -- guarda el resultado en v_id_pedido, v_estado
          FROM detalle_pedido dp                                          -- de la tabla detalle_pedido (alias dp)
          JOIN pedido         pe ON pe.id_pedido = dp.id_pedido           -- une con la tabla pedido para traer sus datos
          JOIN estado_pedido  es ON es.id_estado = pe.id_estado           -- une con la tabla estado_pedido para traer sus datos
         WHERE dp.id_detalle = p_id_detalle;                              -- solo las filas donde dp.id_detalle = p_id_detalle

        IF v_estado <> 'Pendiente' THEN                                   -- comprueba: v_estado <> 'Pendiente'
            v_msg := 'solo se pueden modificar pedidos Pendiente (este esta ' || v_estado || ').';  -- guarda en v_msg: 'solo se pueden modificar pedidos P...
            RAISE e_regla;                                                -- salta al manejador de e_regla (una regla de negocio incumplida)
        END IF;                                                           -- fin del IF

        DELETE FROM detalle_pedido WHERE id_detalle = p_id_detalle;       -- borra de la tabla detalle_pedido solo la fila indicada

        UPDATE pedido                                                     -- actualiza la tabla pedido
           SET monto_total = pkg_funciones_compra.fn_total_pedido(v_id_pedido)  -- nuevo valor de monto_total
         WHERE id_pedido = v_id_pedido;                                   -- solo las filas donde id_pedido = v_id_pedido

        COMMIT;                                                           -- guarda los cambios de forma permanente
    EXCEPTION                                                             -- si algo falla, el control pasa a este manejador de errores
        WHEN e_invalido THEN                                              -- si ocurre: parametros invalidos
            ROLLBACK;                                                     -- deshace los cambios para no dejar datos a medias
            RAISE_APPLICATION_ERROR(-20005, 'sp_eliminar_detalle: el id es obligatorio.');  -- informa el error -20005: parametros invalidos
        WHEN e_regla THEN                                                 -- si ocurre: una regla de negocio incumplida
            ROLLBACK;                                                     -- deshace los cambios para no dejar datos a medias
            RAISE_APPLICATION_ERROR(-20006, 'sp_eliminar_detalle: ' || v_msg);  -- informa el error -20006: no se cumple una regla de negocio
        WHEN NO_DATA_FOUND THEN                                           -- si ocurre: el registro buscado no existe
            ROLLBACK;                                                     -- deshace los cambios para no dejar datos a medias
            RAISE_APPLICATION_ERROR(-20002, 'sp_eliminar_detalle: la linea no existe.');  -- informa el error -20002: el registro no existe
        WHEN OTHERS THEN                                                  -- si ocurre: cualquier otro error inesperado
            ROLLBACK;                                                     -- deshace los cambios para no dejar datos a medias
            RAISE_APPLICATION_ERROR(-20999, 'sp_eliminar_detalle: ' || SQLERRM);  -- informa el error -20999: error inesperado
    END sp_eliminar_detalle;                                              -- fin del procedimiento

    -- Lista las lineas de un pedido con nombres y subtotal.
    PROCEDURE sp_listar_detalles_pedido (                                 -- procedimiento sp_listar_detalles_pedido del paquete (recibe parametros)
        p_id_pedido IN  NUMBER,                                           -- parametro de entrada: id pedido
        p_cursor    OUT SYS_REFCURSOR                                     -- cursor de salida con el resultado (lo lee quien llama)
    )                                                                     -- fin de los parametros
    AS                                                                    -- empieza la zona de declaraciones
    BEGIN                                                                 -- inicia la logica del procedimiento
        OPEN p_cursor FOR                                                 -- abre el cursor de salida con la consulta de abajo
            SELECT id_detalle, id_pedido, id_producto, nombre_producto, id_tamano, descripcion_tamano,  -- consulta columnas: id_detalle, id_pedido, id_producto, nombre_produc...
                   id_material, nombre_material, cantidad, precio_unitario, subtotal_linea, texto_personalizado  -- columnas: id_material, nombre_material, cantidad, precio_un...
              FROM v_detalle_pedido_completo                              -- de la tabla v_detalle_pedido_completo
             WHERE id_pedido = p_id_pedido                                -- solo las filas donde id_pedido = p_id_pedido
             ORDER BY id_detalle;                                         -- ordena por id_detalle
    END sp_listar_detalles_pedido;                                        -- fin del procedimiento
END pkg_detalle_pedido;  -- fin del cuerpo del paquete
/

-- ----------------------------------------------------------------------------------------------------
-- PAQUETE PKG_REPORTES_COMPRA: Reportes con cursor del modulo compra
-- ----------------------------------------------------------------------------------------------------
CREATE OR REPLACE PACKAGE pkg_reportes_compra AS  -- especificacion del paquete pkg_reportes_compra: lo que se puede llamar desde afuera

    -- Reporte con cursor explicito: cantidad y monto de pedidos por estado.
    PROCEDURE sp_reporte_pedidos_por_estado (                             -- declara el procedimiento sp_reporte_pedidos_por_estado
        p_cursor OUT SYS_REFCURSOR                                        -- cursor de salida con el resultado (lo lee quien llama)
    );                                                                    -- fin de los parametros

    -- Reporte con cursor explicito: productos mas vendidos sin contar cancelados.
    PROCEDURE sp_reporte_productos_vendidos (                             -- declara el procedimiento sp_reporte_productos_vendidos
        p_cursor OUT SYS_REFCURSOR                                        -- cursor de salida con el resultado (lo lee quien llama)
    );                                                                    -- fin de los parametros
END pkg_reportes_compra;  -- fin de la especificacion
/

CREATE OR REPLACE PACKAGE BODY pkg_reportes_compra AS  -- cuerpo del paquete pkg_reportes_compra: el codigo de cada procedimiento/funcion

    -- Reporte con cursor explicito: cantidad y monto de pedidos por estado.
    PROCEDURE sp_reporte_pedidos_por_estado (                             -- procedimiento sp_reporte_pedidos_por_estado del paquete (recibe parametros)
        p_cursor OUT SYS_REFCURSOR                                        -- cursor de salida con el resultado (lo lee quien llama)
    )                                                                     -- fin de los parametros
    AS                                                                    -- empieza la zona de declaraciones
        CURSOR c_estados IS                                               -- cursor explicito c_estados: recorre las filas de la consulta de abajo
            SELECT es.id_estado,                                          -- consulta columnas: id_estado
                   es.nombre_estado,                                      -- columnas: nombre_estado
                   COUNT(pe.id_pedido)        AS cantidad,                -- cuenta los registros (cantidad)
                   NVL(SUM(pe.monto_total), 0) AS total                   -- suma los valores (total)
              FROM estado_pedido es                                       -- de la tabla estado_pedido (alias es)
              LEFT JOIN pedido pe ON pe.id_estado = es.id_estado          -- une con la tabla pedido para traer sus datos
             GROUP BY es.id_estado, es.nombre_estado                      -- agrupa por es.id_estado, es.nombre_estado
             ORDER BY es.id_estado;                                       -- ordena por es.id_estado
    BEGIN                                                                 -- inicia la logica del procedimiento
        FOR r IN c_estados LOOP                                           -- recorre el cursor c_estados fila por fila (r es la fila actual)
            DBMS_OUTPUT.PUT_LINE('PROCESAMIENTO CURSOR -> Estado: ' || r.nombre_estado ||  -- imprime el resultado en pantalla
                                 ' | Pedidos: ' || r.cantidad || ' | Total: ' || r.total);  -- continua la instruccion anterior
        END LOOP;                                                         -- fin del ciclo

        OPEN p_cursor FOR                                                 -- abre el cursor de salida con la consulta de abajo
            SELECT es.id_estado,                                          -- consulta columnas: id_estado
                   es.nombre_estado,                                      -- columnas: nombre_estado
                   COUNT(pe.id_pedido)        AS cantidad_pedidos,        -- cuenta los registros (cantidad_pedidos)
                   NVL(SUM(pe.monto_total), 0) AS monto_total             -- suma los valores (monto_total)
              FROM estado_pedido es                                       -- de la tabla estado_pedido (alias es)
              LEFT JOIN pedido pe ON pe.id_estado = es.id_estado          -- une con la tabla pedido para traer sus datos
             GROUP BY es.id_estado, es.nombre_estado                      -- agrupa por es.id_estado, es.nombre_estado
             ORDER BY es.id_estado;                                       -- ordena por es.id_estado
    END sp_reporte_pedidos_por_estado;                                    -- fin del procedimiento

    -- Reporte con cursor explicito: productos mas vendidos sin contar cancelados.
    PROCEDURE sp_reporte_productos_vendidos (                             -- procedimiento sp_reporte_productos_vendidos del paquete (recibe parametros)
        p_cursor OUT SYS_REFCURSOR                                        -- cursor de salida con el resultado (lo lee quien llama)
    )                                                                     -- fin de los parametros
    AS                                                                    -- empieza la zona de declaraciones
        CURSOR c_ventas IS                                                -- cursor explicito c_ventas: recorre las filas de la consulta de abajo
            SELECT p.id_producto,                                         -- consulta columnas: id_producto
                   p.nombre_producto,                                     -- columnas: nombre_producto
                   SUM(dp.cantidad)                       AS unidades,    -- suma los valores (unidades)
                   SUM(dp.cantidad * dp.precio_unitario)  AS ingresos     -- suma los valores (ingresos)
              FROM detalle_pedido dp                                      -- de la tabla detalle_pedido (alias dp)
              JOIN pedido         pe ON pe.id_pedido = dp.id_pedido       -- une con la tabla pedido para traer sus datos
              JOIN estado_pedido  es ON es.id_estado = pe.id_estado       -- une con la tabla estado_pedido para traer sus datos
              JOIN producto       p  ON p.id_producto = dp.id_producto    -- une con la tabla producto para traer sus datos
             WHERE es.nombre_estado <> 'Cancelado'                        -- solo las filas donde es.nombre_estado <> 'Cancelado'
             GROUP BY p.id_producto, p.nombre_producto                    -- agrupa por p.id_producto, p.nombre_producto
             ORDER BY unidades DESC, p.id_producto;                       -- ordena por unidades DESC, p.id_producto
    BEGIN                                                                 -- inicia la logica del procedimiento
        FOR r IN c_ventas LOOP                                            -- recorre el cursor c_ventas fila por fila (r es la fila actual)
            DBMS_OUTPUT.PUT_LINE('PROCESAMIENTO CURSOR -> Producto: ' || r.nombre_producto ||  -- imprime el resultado en pantalla
                                 ' | Unidades: ' || r.unidades || ' | Ingresos: ' || r.ingresos);  -- continua la instruccion anterior
        END LOOP;                                                         -- fin del ciclo

        OPEN p_cursor FOR                                                 -- abre el cursor de salida con la consulta de abajo
            SELECT p.id_producto,                                         -- consulta columnas: id_producto
                   p.nombre_producto,                                     -- columnas: nombre_producto
                   SUM(dp.cantidad)                       AS unidades_vendidas,  -- suma los valores (unidades_vendidas)
                   SUM(dp.cantidad * dp.precio_unitario)  AS ingresos     -- suma los valores (ingresos)
              FROM detalle_pedido dp                                      -- de la tabla detalle_pedido (alias dp)
              JOIN pedido         pe ON pe.id_pedido = dp.id_pedido       -- une con la tabla pedido para traer sus datos
              JOIN estado_pedido  es ON es.id_estado = pe.id_estado       -- une con la tabla estado_pedido para traer sus datos
              JOIN producto       p  ON p.id_producto = dp.id_producto    -- une con la tabla producto para traer sus datos
             WHERE es.nombre_estado <> 'Cancelado'                        -- solo las filas donde es.nombre_estado <> 'Cancelado'
             GROUP BY p.id_producto, p.nombre_producto                    -- agrupa por p.id_producto, p.nombre_producto
             ORDER BY unidades_vendidas DESC, p.id_producto;              -- ordena por unidades_vendidas DESC, p.id_producto
    END sp_reporte_productos_vendidos;                                    -- fin del procedimiento
END pkg_reportes_compra;  -- fin del cuerpo del paquete
/

-- ====================================================================================================
-- PARTE 5. TRIGGERS DE LAS TABLAS 1 A 3 (rol, usuario, usuario_rol)
-- ====================================================================================================
-- ============================================================================
-- TRIGGERS DE LAS TABLAS 1 A 3: rol, usuario, usuario_rol
-- SC-504 Lenguajes de Base de Datos - Proyecto integrador - Grupo 3
-- Requiere: 01_tablas_y_secuencias.sql y 02_datos_iniciales.sql (instalar despues de 07).
-- Dos triggers por accion (INSERT, UPDATE, DELETE) = 6 triggers, y las 3 tablas tienen al menos uno.
-- Codigos de error propios: -20101 a -20107 (los -20111 a -20118 son de los triggers 4 a 6;
-- los -20001 a -20006 y -20999 son de los procedimientos y los lee la aplicacion).
-- Los triggers son bloques nominados de PL/SQL (DECLARE / BEGIN / EXCEPTION / END) que Oracle
-- ejecuta solos cuando ocurre un INSERT, UPDATE o DELETE sobre la tabla.
-- Nota: cada linea de codigo lleva su comentario "-- ..." al final; la barra "/" sola en su
-- linea es el terminador que le dice a SQL Developer que ejecute el bloque.
-- ============================================================================

-- ===================== INSERT =====================

-- Trigger 1 (INSERT en rol): normaliza el nombre del rol y valida su formato con una expresion regular
CREATE OR REPLACE TRIGGER trg_rol_bi                -- crea o reemplaza el trigger trg_rol_bi
BEFORE INSERT ON rol                                -- se dispara ANTES de cada INSERT en la tabla rol
FOR EACH ROW                                        -- una vez por cada fila que se inserta
DECLARE                                             -- seccion de variables
    v_valido NUMBER;                                -- guarda 1 si el nombre cumple el patron, 0 si no
BEGIN                                               -- inicio del cuerpo del trigger
    :NEW.nombre_rol := UPPER(TRIM(:NEW.nombre_rol));    -- quita espacios y deja el nombre en mayusculas

    SELECT COUNT(*)                                 -- cuenta si el nombre cumple el patron
      INTO v_valido                                 -- y guarda el resultado en v_valido
      FROM dual                                     -- tabla de una sola fila para evaluar la expresion
     WHERE REGEXP_LIKE(:NEW.nombre_rol, '^[A-Z0-9_]{3,30}$');   -- solo letras, numeros y guion bajo, de 3 a 30 caracteres

    IF v_valido = 0 THEN                            -- si el nombre no cumple el patron
        RAISE_APPLICATION_ERROR(-20101, 'El nombre del rol solo admite letras, numeros y guion bajo (3 a 30 caracteres).');   -- rechaza el INSERT con el error -20101
    END IF;                                         -- fin de la validacion
END;                                                -- fin del trigger
/

-- Trigger 2 (INSERT en usuario): limpia nombre y correo y valida el formato del correo con una expresion regular
CREATE OR REPLACE TRIGGER trg_usuario_bi            -- crea o reemplaza el trigger trg_usuario_bi
BEFORE INSERT ON usuario                            -- se dispara ANTES de cada INSERT en la tabla usuario
FOR EACH ROW                                        -- una vez por cada usuario que se inserta
DECLARE                                             -- seccion de variables
    v_valido NUMBER;                                -- guarda 1 si el correo cumple el patron, 0 si no
BEGIN                                               -- inicio del cuerpo del trigger
    :NEW.nombre := TRIM(:NEW.nombre);               -- quita espacios sobrantes del nombre
    :NEW.correo := LOWER(TRIM(:NEW.correo));        -- quita espacios y guarda el correo en minusculas

    SELECT COUNT(*)                                 -- cuenta si el correo cumple el patron
      INTO v_valido                                 -- y guarda el resultado en v_valido
      FROM dual                                     -- tabla de una sola fila para evaluar la expresion
     WHERE REGEXP_LIKE(:NEW.correo, '^[a-z0-9._%+-]+@[a-z0-9.-]+\.[a-z]{2,}$');   -- formato usuario@dominio.extension

    IF v_valido = 0 THEN                            -- si el correo no tiene formato valido
        RAISE_APPLICATION_ERROR(-20102, 'El correo no tiene un formato valido (usuario@dominio.com).');   -- rechaza el INSERT con el error -20102
    END IF;                                         -- fin de la validacion
END;                                                -- fin del trigger
/

-- ===================== UPDATE =====================

-- Trigger 3 (UPDATE en rol): impide renombrar los roles base ADMIN y CLIENTE
CREATE OR REPLACE TRIGGER trg_rol_bu                -- crea o reemplaza el trigger trg_rol_bu
BEFORE UPDATE OF nombre_rol ON rol                  -- se dispara ANTES de actualizar la columna nombre_rol
FOR EACH ROW                                        -- una vez por cada rol que se actualiza
BEGIN                                               -- inicio del cuerpo del trigger
    IF :OLD.nombre_rol IN ('ADMIN', 'CLIENTE') AND :NEW.nombre_rol <> :OLD.nombre_rol THEN   -- si es un rol base y el nombre cambia
        RAISE_APPLICATION_ERROR(-20103, 'Los roles base ADMIN y CLIENTE no se pueden renombrar.');   -- rechaza el UPDATE con el error -20103
    END IF;                                         -- fin de la validacion
END;                                                -- fin del trigger
/

-- Trigger 4 (UPDATE en usuario): protege la fecha de registro y valida el correo nuevo con una expresion regular
CREATE OR REPLACE TRIGGER trg_usuario_bu            -- crea o reemplaza el trigger trg_usuario_bu
BEFORE UPDATE OF nombre, correo, fecha_registro ON usuario   -- se dispara ANTES de actualizar nombre, correo o fecha (no al cambiar la contrasena)
FOR EACH ROW                                        -- una vez por cada usuario que se actualiza
DECLARE                                             -- seccion de variables
    v_valido NUMBER;                                -- guarda 1 si el correo cumple el patron, 0 si no
BEGIN                                               -- inicio del cuerpo del trigger
    IF :NEW.fecha_registro <> :OLD.fecha_registro THEN   -- si se intenta cambiar la fecha en que se registro el usuario
        RAISE_APPLICATION_ERROR(-20105, 'La fecha de registro del usuario no se puede modificar.');   -- rechaza el UPDATE con el error -20105
    END IF;                                         -- fin de la validacion de la fecha

    :NEW.nombre := TRIM(:NEW.nombre);               -- quita espacios sobrantes del nombre
    :NEW.correo := LOWER(TRIM(:NEW.correo));        -- quita espacios y guarda el correo en minusculas

    SELECT COUNT(*)                                 -- cuenta si el correo cumple el patron
      INTO v_valido                                 -- y guarda el resultado en v_valido
      FROM dual                                     -- tabla de una sola fila para evaluar la expresion
     WHERE REGEXP_LIKE(:NEW.correo, '^[a-z0-9._%+-]+@[a-z0-9.-]+\.[a-z]{2,}$');   -- formato usuario@dominio.extension

    IF v_valido = 0 THEN                            -- si el correo nuevo no tiene formato valido
        RAISE_APPLICATION_ERROR(-20104, 'El correo no tiene un formato valido (usuario@dominio.com).');   -- rechaza el UPDATE con el error -20104
    END IF;                                         -- fin de la validacion del correo
END;                                                -- fin del trigger
/

-- ===================== DELETE =====================

-- Trigger 5 (DELETE en rol): impide borrar los roles base ADMIN y CLIENTE
CREATE OR REPLACE TRIGGER trg_rol_bd                -- crea o reemplaza el trigger trg_rol_bd
BEFORE DELETE ON rol                                -- se dispara ANTES de cada DELETE en la tabla rol
FOR EACH ROW                                        -- una vez por cada rol que se borra
BEGIN                                               -- inicio del cuerpo del trigger
    IF :OLD.nombre_rol IN ('ADMIN', 'CLIENTE') THEN -- si el rol que se borra es uno de los roles base
        RAISE_APPLICATION_ERROR(-20106, 'Los roles base ADMIN y CLIENTE no se pueden eliminar.');   -- rechaza el DELETE con el error -20106
    END IF;                                         -- fin de la validacion
END;                                                -- fin del trigger
/

-- Trigger 6 (DELETE en usuario_rol): impide quitarle el rol ADMIN a la cuenta administradora principal
CREATE OR REPLACE TRIGGER trg_usuario_rol_bd        -- crea o reemplaza el trigger trg_usuario_rol_bd
BEFORE DELETE ON usuario_rol                        -- se dispara ANTES de cada DELETE en la tabla usuario_rol
FOR EACH ROW                                        -- una vez por cada asignacion que se borra
DECLARE                                             -- seccion de variables
    v_rol    rol.nombre_rol%TYPE;                   -- guarda el nombre del rol que se quiere quitar
    v_correo usuario.correo%TYPE;                   -- guarda el correo del usuario al que se le quita
BEGIN                                               -- inicio del cuerpo del trigger
    SELECT nombre_rol                               -- obtiene el nombre del rol
      INTO v_rol                                    -- y lo guarda en v_rol
      FROM rol                                      -- de la tabla de roles
     WHERE id_rol = :OLD.id_rol;                    -- usando el rol de la asignacion que se borra

    IF v_rol = 'ADMIN' THEN                         -- solo importa si el rol que se quita es ADMIN
        SELECT correo                               -- obtiene el correo del usuario
          INTO v_correo                             -- y lo guarda en v_correo
          FROM usuario                              -- de la tabla de usuarios
         WHERE id_usuario = :OLD.id_usuario;        -- usando el usuario de la asignacion que se borra

        IF LOWER(v_correo) = 'admin@ejemplo.com' THEN   -- si es la cuenta administradora principal
            RAISE_APPLICATION_ERROR(-20107, 'No se puede quitar el rol ADMIN a la cuenta administradora principal.');   -- rechaza el DELETE con el error -20107
        END IF;                                     -- fin de la validacion de la cuenta
    END IF;                                         -- fin de la validacion del rol
END;                                                -- fin del trigger
/

-- ====================================================================================================
-- PARTE 6. TRIGGERS DE LAS TABLAS 4 A 6 (direccion_envio, estado_pedido, pedido)
-- ====================================================================================================
-- ============================================================================
-- TRIGGERS DE LAS TABLAS 4 A 6: estado_pedido, direccion_envio, pedido
-- SC-504 Lenguajes de Base de Datos - Proyecto integrador - Grupo 3
-- Requiere: 01_tablas_y_secuencias.sql y 02_datos_iniciales.sql (instalar despues de 07).
-- Dos triggers por accion (INSERT, UPDATE, DELETE) = 6 triggers.
-- Codigos de error propios de los triggers: -20111 a -20118 (no chocan con los
-- -20001 a -20006 y -20999 que ya usan y leen los procedimientos y la aplicacion).
-- Nota: cada linea de codigo lleva su comentario "-- ..." al final; la barra "/"
-- sola en su linea es el terminador que le dice a SQL Developer que ejecute el bloque.
-- ============================================================================

-- ===================== INSERT =====================

-- Trigger 1 (INSERT): normaliza los textos de la direccion antes de guardarla
CREATE OR REPLACE TRIGGER trg_direccion_bi          -- crea o reemplaza el trigger llamado trg_direccion_bi
BEFORE INSERT ON direccion_envio                    -- se dispara ANTES de cada INSERT en direccion_envio
FOR EACH ROW                                        -- una vez por cada fila que se inserta
BEGIN                                               -- inicio del cuerpo del trigger
    :NEW.provincia     := INITCAP(TRIM(:NEW.provincia));      -- quita espacios y deja la provincia con inicial mayuscula
    :NEW.canton        := INITCAP(TRIM(:NEW.canton));         -- igual para el canton
    :NEW.distrito      := INITCAP(TRIM(:NEW.distrito));       -- igual para el distrito
    :NEW.senas_exactas := TRIM(:NEW.senas_exactas);           -- quita espacios sobrantes de las senas exactas
    :NEW.codigo_postal := TRIM(:NEW.codigo_postal);           -- quita espacios sobrantes del codigo postal
END;                                                -- fin del trigger
/

-- Trigger 2 (INSERT): valida el monto y que la direccion sea del mismo usuario del pedido
CREATE OR REPLACE TRIGGER trg_pedido_bi             -- crea o reemplaza el trigger trg_pedido_bi
BEFORE INSERT ON pedido                             -- se dispara ANTES de cada INSERT en pedido
FOR EACH ROW                                        -- una vez por cada pedido que se inserta
DECLARE                                             -- seccion de variables
    v_existe NUMBER;                                -- guarda cuantas direcciones coinciden con usuario y direccion
BEGIN                                               -- inicio del cuerpo del trigger
    IF :NEW.monto_total < 0 THEN                    -- si el monto del pedido es negativo
        RAISE_APPLICATION_ERROR(-20111, 'El monto total del pedido no puede ser negativo.');   -- rechaza el INSERT con el error -20111
    END IF;                                         -- fin de la validacion del monto

    SELECT COUNT(*)                                 -- cuenta las direcciones que cumplen la condicion
      INTO v_existe                                 -- y guarda el resultado en v_existe
      FROM direccion_envio                          -- buscando en la tabla de direcciones
     WHERE id_direccion = :NEW.id_direccion         -- la direccion indicada en el pedido
       AND id_usuario   = :NEW.id_usuario;          -- que ademas pertenezca al usuario del pedido

    IF v_existe = 0 THEN                            -- si no hay coincidencia, la direccion es de otro usuario o no existe
        RAISE_APPLICATION_ERROR(-20112, 'La direccion de envio no pertenece al usuario del pedido.');   -- rechaza el INSERT con el error -20112
    END IF;                                         -- fin de la validacion de la direccion

    IF :NEW.fecha_pedido IS NULL THEN               -- si no se indico la fecha del pedido
        :NEW.fecha_pedido := SYSDATE;               -- se usa la fecha y hora actuales
    END IF;                                         -- fin de la fecha por defecto
END;                                                -- fin del trigger
/

-- ===================== UPDATE =====================

-- Trigger 3 (UPDATE): impide renombrar un estado que ya esta en uso por pedidos
CREATE OR REPLACE TRIGGER trg_estado_bu             -- crea o reemplaza el trigger trg_estado_bu
BEFORE UPDATE OF nombre_estado ON estado_pedido     -- se dispara ANTES de actualizar la columna nombre_estado
FOR EACH ROW                                        -- una vez por cada estado que se actualiza
DECLARE                                             -- seccion de variables
    v_en_uso NUMBER;                                -- guarda cuantos pedidos usan este estado
BEGIN                                               -- inicio del cuerpo del trigger
    SELECT COUNT(*)                                 -- cuenta los pedidos que usan el estado
      INTO v_en_uso                                 -- y guarda el resultado en v_en_uso
      FROM pedido                                   -- buscando en la tabla de pedidos
     WHERE id_estado = :OLD.id_estado;              -- los que tienen el estado que se quiere renombrar

    IF v_en_uso > 0 THEN                            -- si al menos un pedido usa el estado
        RAISE_APPLICATION_ERROR(-20113, 'No se puede renombrar un estado que tiene pedidos asociados.');   -- rechaza el UPDATE con el error -20113
    END IF;                                         -- fin de la validacion
END;                                                -- fin del trigger
/

-- Trigger 4 (UPDATE): protege los pedidos cerrados y las reglas de cambio de un pedido
CREATE OR REPLACE TRIGGER trg_pedido_bu             -- crea o reemplaza el trigger trg_pedido_bu
BEFORE UPDATE ON pedido                             -- se dispara ANTES de cada UPDATE en pedido
FOR EACH ROW                                        -- una vez por cada pedido que se actualiza
DECLARE                                             -- seccion de variables
    v_estado_actual estado_pedido.nombre_estado%TYPE;   -- guarda el nombre del estado que tenia el pedido antes del cambio
BEGIN                                               -- inicio del cuerpo del trigger
    SELECT nombre_estado                            -- obtiene el nombre del estado
      INTO v_estado_actual                          -- y lo guarda en v_estado_actual
      FROM estado_pedido                            -- de la tabla de estados
     WHERE id_estado = :OLD.id_estado;              -- usando el estado anterior del pedido

    IF v_estado_actual IN ('Entregado', 'Cancelado') THEN   -- si el pedido ya estaba cerrado
        RAISE_APPLICATION_ERROR(-20114, 'No se puede modificar un pedido ' || v_estado_actual || '.');   -- rechaza cualquier cambio con el error -20114
    END IF;                                         -- fin de la validacion de pedidos cerrados

    IF :NEW.id_usuario <> :OLD.id_usuario THEN      -- si se intenta pasar el pedido a otro usuario
        RAISE_APPLICATION_ERROR(-20115, 'No se puede cambiar el usuario dueno del pedido.');   -- rechaza el cambio con el error -20115
    END IF;                                         -- fin de la validacion del dueno

    IF :NEW.id_direccion <> :OLD.id_direccion AND v_estado_actual = 'Enviado' THEN   -- si cambia la direccion de un pedido ya enviado
        RAISE_APPLICATION_ERROR(-20116, 'No se puede cambiar la direccion de un pedido ya enviado.');   -- rechaza el cambio con el error -20116
    END IF;                                         -- fin de la validacion de la direccion
END;                                                -- fin del trigger
/

-- ===================== DELETE =====================

-- Trigger 5 (DELETE): impide borrar una direccion que tiene pedidos
CREATE OR REPLACE TRIGGER trg_direccion_bd          -- crea o reemplaza el trigger trg_direccion_bd
BEFORE DELETE ON direccion_envio                    -- se dispara ANTES de cada DELETE en direccion_envio
FOR EACH ROW                                        -- una vez por cada direccion que se borra
DECLARE                                             -- seccion de variables
    v_pedidos NUMBER;                               -- guarda cuantos pedidos usan la direccion
BEGIN                                               -- inicio del cuerpo del trigger
    SELECT COUNT(*)                                 -- cuenta los pedidos que usan la direccion
      INTO v_pedidos                                -- y guarda el resultado en v_pedidos
      FROM pedido                                   -- buscando en la tabla de pedidos
     WHERE id_direccion = :OLD.id_direccion;        -- los que apuntan a la direccion que se quiere borrar

    IF v_pedidos > 0 THEN                           -- si al menos un pedido usa la direccion
        RAISE_APPLICATION_ERROR(-20117, 'No se puede eliminar una direccion asociada a pedidos.');   -- rechaza el DELETE con el error -20117
    END IF;                                         -- fin de la validacion
END;                                                -- fin del trigger
/

-- Trigger 6 (DELETE): solo deja borrar pedidos en estado Pendiente o Cancelado
CREATE OR REPLACE TRIGGER trg_pedido_bd             -- crea o reemplaza el trigger trg_pedido_bd
BEFORE DELETE ON pedido                             -- se dispara ANTES de cada DELETE en pedido
FOR EACH ROW                                        -- una vez por cada pedido que se borra
DECLARE                                             -- seccion de variables
    v_estado estado_pedido.nombre_estado%TYPE;      -- guarda el nombre del estado del pedido
BEGIN                                               -- inicio del cuerpo del trigger
    SELECT nombre_estado                            -- obtiene el nombre del estado
      INTO v_estado                                 -- y lo guarda en v_estado
      FROM estado_pedido                            -- de la tabla de estados
     WHERE id_estado = :OLD.id_estado;              -- usando el estado del pedido que se borra

    IF v_estado NOT IN ('Pendiente', 'Cancelado') THEN   -- si el pedido no esta Pendiente ni Cancelado
        RAISE_APPLICATION_ERROR(-20118, 'Solo se pueden eliminar pedidos Pendientes o Cancelados.');   -- rechaza el DELETE con el error -20118
    END IF;                                         -- fin de la validacion
END;                                                -- fin del trigger
/

-- ====================================================================================================
-- PARTE 7. PAQUETE DE CONSULTAS CON EXPRESIONES REGULARES
-- ====================================================================================================
-- ============================================================================
-- PAQUETE pkg_consultas_regex: consultas con EXPRESIONES REGULARES
-- SC-504 Lenguajes de Base de Datos - Proyecto integrador - Grupo 3
-- Requiere: 01_tablas_y_secuencias.sql (instalar despues de 07).
-- Un paquete se crea en dos partes: la ESPECIFICACION (lo que se ve desde afuera: solo declara)
-- y el CUERPO (PACKAGE BODY: aqui va el codigo de cada subprograma).
-- Aqui hay 4 procedimientos con consultas que usan expresiones regulares y devuelven un cursor
-- de sistema (SYS_REFCURSOR, que tambien puede leer la aplicacion), mas 1 funcion.
-- Funciones regulares usadas: REGEXP_LIKE, REGEXP_SUBSTR y REGEXP_REPLACE.
-- Nota: cada linea de codigo lleva su comentario "-- ..." al final; la barra "/" sola en su
-- linea es el terminador que le dice a SQL Developer que ejecute el bloque.
-- ============================================================================

-- ===================== ESPECIFICACION =====================
CREATE OR REPLACE PACKAGE pkg_consultas_regex AS    -- crea o reemplaza la especificacion del paquete
    MENSAJE VARCHAR2(100) := 'ERROR EN PKG_CONSULTAS_REGEX';   -- variable publica: texto base de los mensajes de error

    -- Consulta 1 (usuario): cuenta los usuarios por dominio de correo
    PROCEDURE correos_por_dominio (p_cursor OUT SYS_REFCURSOR);   -- devuelve dominio y cantidad de usuarios

    -- Consulta 2 (producto): busca productos cuyo nombre o descripcion cumplan un patron
    PROCEDURE buscar_productos (p_patron IN VARCHAR2, p_cursor OUT SYS_REFCURSOR);   -- recibe el patron y devuelve los productos

    -- Consulta 3 (direccion_envio): lista las direcciones con codigo postal mal escrito
    PROCEDURE codigos_postales_invalidos (p_cursor OUT SYS_REFCURSOR);   -- devuelve las direcciones que no tienen 5 digitos

    -- Consulta 4 (mensaje_contacto): lista los mensajes que traen un telefono escrito
    PROCEDURE mensajes_con_telefono (p_cursor OUT SYS_REFCURSOR);   -- devuelve el mensaje y el telefono encontrado

    -- Funcion: deja un texto sin espacios sobrantes
    FUNCTION limpiar_espacios (p_texto IN VARCHAR2) RETURN VARCHAR2;   -- recibe un texto y devuelve el texto limpio
END pkg_consultas_regex;                            -- fin de la especificacion
/

-- ===================== CUERPO =====================
CREATE OR REPLACE PACKAGE BODY pkg_consultas_regex AS   -- crea o reemplaza el cuerpo del paquete
    v_ultima_consulta DATE;                         -- variable privada: fecha y hora de la ultima consulta ejecutada

    -- ---------- Consulta 1 ----------
    PROCEDURE correos_por_dominio (p_cursor OUT SYS_REFCURSOR) IS   -- implementa el procedimiento declarado arriba
    BEGIN                                           -- inicio del procedimiento
        OPEN p_cursor FOR                           -- abre el cursor de sistema para la consulta siguiente
            SELECT REGEXP_SUBSTR(correo, '@(.+)$', 1, 1, NULL, 1) AS dominio,   -- extrae lo que va despues de la @ (el grupo entre parentesis)
                   COUNT(*)                                       AS cantidad    -- cuenta los usuarios de ese dominio
              FROM usuario                          -- de la tabla de usuarios
             GROUP BY REGEXP_SUBSTR(correo, '@(.+)$', 1, 1, NULL, 1)   -- agrupa por dominio
             ORDER BY cantidad DESC, dominio;       -- primero los dominios con mas usuarios
        v_ultima_consulta := SYSDATE;               -- guarda cuando se hizo la consulta
    EXCEPTION                                       -- si algo falla
        WHEN OTHERS THEN                            -- cualquier error
            RAISE_APPLICATION_ERROR(-20999, MENSAJE || ' correos_por_dominio: ' || SQLERRM);   -- lo informa con el codigo -20999
    END correos_por_dominio;                        -- fin del procedimiento

    -- ---------- Consulta 2 ----------
    PROCEDURE buscar_productos (p_patron IN VARCHAR2, p_cursor OUT SYS_REFCURSOR) IS   -- implementa el procedimiento declarado arriba
    BEGIN                                           -- inicio del procedimiento
        IF p_patron IS NULL OR TRIM(p_patron) IS NULL THEN   -- si no se envio ningun patron
            RAISE_APPLICATION_ERROR(-20005, 'buscar_productos: el patron es obligatorio.');   -- error -20005 (parametros invalidos)
        END IF;                                     -- fin de la validacion

        OPEN p_cursor FOR                           -- abre el cursor de sistema para la consulta siguiente
            SELECT id_producto,                     -- codigo del producto
                   nombre_producto,                 -- nombre del producto
                   descripcion,                     -- descripcion del producto
                   precio_base                      -- precio base del producto
              FROM producto                         -- de la tabla de productos
             WHERE REGEXP_LIKE(nombre_producto, p_patron, 'i')   -- el nombre cumple el patron (la 'i' ignora mayusculas)
                OR REGEXP_LIKE(descripcion, p_patron, 'i')       -- o la descripcion cumple el patron
             ORDER BY nombre_producto;              -- ordenados por nombre
        v_ultima_consulta := SYSDATE;               -- guarda cuando se hizo la consulta
    EXCEPTION                                       -- si algo falla
        WHEN OTHERS THEN                            -- cualquier error
            IF SQLCODE = -20005 THEN                -- si es el error de parametros que se lanzo arriba
                RAISE;                              -- se vuelve a lanzar tal cual
            END IF;                                 -- fin de la revision
            RAISE_APPLICATION_ERROR(-20999, MENSAJE || ' buscar_productos: ' || SQLERRM);   -- los demas errores usan -20999
    END buscar_productos;                           -- fin del procedimiento

    -- ---------- Consulta 3 ----------
    PROCEDURE codigos_postales_invalidos (p_cursor OUT SYS_REFCURSOR) IS   -- implementa el procedimiento declarado arriba
    BEGIN                                           -- inicio del procedimiento
        OPEN p_cursor FOR                           -- abre el cursor de sistema para la consulta siguiente
            SELECT d.id_direccion,                  -- codigo de la direccion
                   u.nombre,                        -- nombre del usuario dueno de la direccion
                   d.provincia,                     -- provincia de la direccion
                   d.codigo_postal                  -- codigo postal mal escrito
              FROM direccion_envio d                -- de la tabla de direcciones
             INNER JOIN usuario u ON u.id_usuario = d.id_usuario   -- unida con el usuario dueno
             WHERE d.codigo_postal IS NOT NULL      -- solo las que tienen codigo postal
               AND NOT REGEXP_LIKE(d.codigo_postal, '^[0-9]{5}$')  -- que NO sean exactamente 5 digitos
             ORDER BY d.id_direccion;               -- ordenadas por codigo
        v_ultima_consulta := SYSDATE;               -- guarda cuando se hizo la consulta
    EXCEPTION                                       -- si algo falla
        WHEN OTHERS THEN                            -- cualquier error
            RAISE_APPLICATION_ERROR(-20999, MENSAJE || ' codigos_postales_invalidos: ' || SQLERRM);   -- lo informa con el codigo -20999
    END codigos_postales_invalidos;                 -- fin del procedimiento

    -- ---------- Consulta 4 ----------
    PROCEDURE mensajes_con_telefono (p_cursor OUT SYS_REFCURSOR) IS   -- implementa el procedimiento declarado arriba
    BEGIN                                           -- inicio del procedimiento
        OPEN p_cursor FOR                           -- abre el cursor de sistema para la consulta siguiente
            SELECT id_mensaje,                      -- codigo del mensaje
                   nombre_remitente,                -- quien escribio
                   correo_remitente,                -- correo de quien escribio
                   REGEXP_SUBSTR(mensaje, '[0-9]{4}[- ]?[0-9]{4}') AS telefono   -- extrae el telefono (4 digitos, guion o espacio opcional, 4 digitos)
              FROM mensaje_contacto                 -- de la tabla de mensajes
             WHERE REGEXP_LIKE(mensaje, '[0-9]{4}[- ]?[0-9]{4}')   -- solo los mensajes que traen un telefono
             ORDER BY fecha_envio DESC;             -- los mas recientes primero
        v_ultima_consulta := SYSDATE;               -- guarda cuando se hizo la consulta
    EXCEPTION                                       -- si algo falla
        WHEN OTHERS THEN                            -- cualquier error
            RAISE_APPLICATION_ERROR(-20999, MENSAJE || ' mensajes_con_telefono: ' || SQLERRM);   -- lo informa con el codigo -20999
    END mensajes_con_telefono;                      -- fin del procedimiento

    -- ---------- Funcion ----------
    FUNCTION limpiar_espacios (p_texto IN VARCHAR2) RETURN VARCHAR2 IS   -- implementa la funcion declarada arriba
    BEGIN                                           -- inicio de la funcion
        RETURN REGEXP_REPLACE(TRIM(p_texto), '[[:space:]]{2,}', ' ');   -- quita los espacios de los extremos y cambia 2 o mas espacios seguidos por uno solo
    END limpiar_espacios;                           -- fin de la funcion
END pkg_consultas_regex;                            -- fin del cuerpo del paquete
/

