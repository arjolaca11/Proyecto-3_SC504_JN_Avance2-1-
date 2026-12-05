-- Borra todo lo del proyecto (paquetes, vistas, tablas con sus triggers, y secuencias); solo para reinstalar desde cero
-- Los datos se pierden. Los errores "no existe" al correrlo dos veces son normales.

-- Paquetes (cada DROP PACKAGE borra la especificacion y el cuerpo)
BEGIN                                                  -- recorre los paquetes del esquema
    FOR r IN (SELECT object_name FROM user_objects WHERE object_type = 'PACKAGE') LOOP   -- uno por uno
        EXECUTE IMMEDIATE 'DROP PACKAGE ' || r.object_name;                              -- lo borra
    END LOOP;
END;
/

-- Vistas
BEGIN                                                  -- recorre las vistas del esquema
    FOR r IN (SELECT view_name FROM user_views) LOOP   -- una por una
        EXECUTE IMMEDIATE 'DROP VIEW ' || r.view_name; -- la borra
    END LOOP;
END;
/

-- Tablas (de las que dependen de otras a las independientes; los triggers se borran junto con su tabla)
DROP TABLE mensaje_contacto ;
DROP TABLE factura          ;
DROP TABLE detalle_pedido   ;
DROP TABLE pedido           ;
DROP TABLE direccion_envio  ;
DROP TABLE producto_material;
DROP TABLE producto_tamano  ;
DROP TABLE material         ;
DROP TABLE tamano           ;
DROP TABLE estado_pedido    ;
DROP TABLE producto         ;
DROP TABLE categoria        ;
DROP TABLE usuario_rol      ;
DROP TABLE usuario          ;
DROP TABLE rol              ;

-- Secuencias
DROP SEQUENCE seq_mensaje_contacto;
DROP SEQUENCE seq_factura;
DROP SEQUENCE seq_detalle_pedido;
DROP SEQUENCE seq_pedido;
DROP SEQUENCE seq_direccion_envio;
DROP SEQUENCE seq_producto_tamano;
DROP SEQUENCE seq_material;
DROP SEQUENCE seq_tamano;
DROP SEQUENCE seq_estado_pedido;
DROP SEQUENCE seq_producto;
DROP SEQUENCE seq_categoria;
DROP SEQUENCE seq_usuario;
DROP SEQUENCE seq_rol;
