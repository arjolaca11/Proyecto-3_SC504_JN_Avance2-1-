SET SERVEROUTPUT ON;

-- Sesion sin DML paralelo (evita ORA-12860 en la conexion _high); el ROLLBACK evita ORA-12841
ROLLBACK;
ALTER SESSION DISABLE PARALLEL DML;

-- LIMPIEZA PREVIA: borra restos de una prueba anterior que se haya interrumpido
DELETE FROM factura WHERE id_pedido IN (SELECT id_pedido FROM pedido WHERE id_usuario IN (SELECT id_usuario FROM usuario WHERE correo LIKE 'prueba%@ejemplo.com'));
-- trg_pedido_bd solo deja borrar pedidos Pendiente/Cancelado: se apaga un momento para limpiar restos de cualquier estado
ALTER TRIGGER trg_pedido_bd DISABLE;
DELETE FROM pedido WHERE id_usuario IN (SELECT id_usuario FROM usuario WHERE correo LIKE 'prueba%@ejemplo.com');
ALTER TRIGGER trg_pedido_bd ENABLE;
DELETE FROM direccion_envio WHERE id_usuario IN (SELECT id_usuario FROM usuario WHERE correo LIKE 'prueba%@ejemplo.com');
DELETE FROM usuario_rol WHERE id_usuario IN (SELECT id_usuario FROM usuario WHERE correo LIKE 'prueba%@ejemplo.com');
DELETE FROM usuario WHERE correo LIKE 'prueba%@ejemplo.com';
DELETE FROM rol WHERE nombre_rol LIKE 'ROL_PRUEBA%';
DELETE FROM mensaje_contacto WHERE correo_remitente = 'visitante@ejemplo.com';
COMMIT;

-- PRUEBA 1: ROL (insertar, actualizar, obtener, listar, eliminar)
DECLARE
    VARIDROL     rol.id_rol%TYPE;
    VARNOMBRE    rol.nombre_rol%TYPE;
BEGIN
    DBMS_OUTPUT.PUT_LINE('=== 1. ROL ===');
    pkg_rol.sp_rol_insertar('ROL_PRUEBA', VARIDROL);
    DBMS_OUTPUT.PUT_LINE('Rol creado con id: ' || VARIDROL);

    pkg_rol.sp_rol_actualizar(VARIDROL, 'ROL_PRUEBA_2');
    pkg_rol.sp_rol_obtener(VARIDROL, VARNOMBRE);
    DBMS_OUTPUT.PUT_LINE('Rol obtenido (OUT): ' || VARNOMBRE);

    -- Id que no existe: debe devolver N/A
    pkg_rol.sp_rol_obtener(-1, VARNOMBRE);
    DBMS_OUTPUT.PUT_LINE('Rol inexistente (OUT): ' || VARNOMBRE);

    DBMS_OUTPUT.PUT_LINE('Listado de roles:');
    DECLARE
        VARCURSOR SYS_REFCURSOR;
        VARID rol.id_rol%TYPE;
        VARNOMBRE rol.nombre_rol%TYPE;
    BEGIN
        pkg_rol.sp_rol_listar(VARCURSOR);
        LOOP
            FETCH VARCURSOR INTO VARID, VARNOMBRE;
            EXIT WHEN VARCURSOR%NOTFOUND;
            DBMS_OUTPUT.PUT_LINE(VARID || ' | ' || VARNOMBRE);
        END LOOP;
        CLOSE VARCURSOR;
    END;

    pkg_rol.sp_rol_eliminar(VARIDROL);
    DBMS_OUTPUT.PUT_LINE('Rol eliminado');
END;
/

-- PRUEBA 2: USUARIO (insertar, actualizar, contrasena, obtener, listar, funciones, eliminar)
DECLARE
    VARIDUSUARIO usuario.id_usuario%TYPE;
    VARIDOUT     usuario.id_usuario%TYPE;
    VARNOMBRE    usuario.nombre%TYPE;
    VARCORREO    usuario.correo%TYPE;
    VARCLAVE     usuario.contrasena%TYPE;
    VARFECHA     usuario.fecha_registro%TYPE;
    VARTEXTO     VARCHAR2(200);
    VARERROR     BOOLEAN;
BEGIN
    DBMS_OUTPUT.PUT_LINE('=== 2. USUARIO ===');
    pkg_usuario.sp_usuario_insertar('Usuario Prueba', 'prueba@ejemplo.com', 'clave_cifrada_1', VARIDUSUARIO);
    DBMS_OUTPUT.PUT_LINE('Usuario creado con id: ' || VARIDUSUARIO);

    pkg_usuario.sp_usuario_actualizar(VARIDUSUARIO, 'Usuario Prueba Editado', 'prueba@ejemplo.com');
    pkg_usuario.sp_usuario_cambiar_contrasena(VARIDUSUARIO, 'clave_cifrada_2');

    pkg_usuario.sp_usuario_obtener(VARIDUSUARIO, VARNOMBRE, VARCORREO, VARFECHA);
    DBMS_OUTPUT.PUT_LINE('Obtener por id (OUT): ' || VARNOMBRE || ' | ' || VARCORREO || ' | ' || VARFECHA);

    pkg_usuario.sp_usuario_obtener_correo('PRUEBA@ejemplo.com', VARIDOUT, VARNOMBRE, VARCLAVE);
    DBMS_OUTPUT.PUT_LINE('Obtener por correo (OUT): ' || VARIDOUT || ' | ' || VARNOMBRE || ' | ' || VARCLAVE);

    -- Usuario que no existe: debe devolver N/A
    pkg_usuario.sp_usuario_obtener(-1, VARNOMBRE, VARCORREO, VARFECHA);
    DBMS_OUTPUT.PUT_LINE('Usuario inexistente (OUT): ' || VARNOMBRE || ' | ' || VARCORREO);

    DBMS_OUTPUT.PUT_LINE('Existe el correo (1 = si): ' || pkg_funciones_usuarios.fn_usuario_existe_correo('prueba@ejemplo.com'));
    DBMS_OUTPUT.PUT_LINE('Existe otro correo (0 = no): ' || pkg_funciones_usuarios.fn_usuario_existe_correo('no_existe@ejemplo.com'));

    -- Funcion con pout_error, igual que el ejemplo del profesor
    VARTEXTO := pkg_funciones_usuarios.fn_usuario_nombre(VARIDUSUARIO, VARERROR);
    IF VARERROR THEN
        DBMS_OUTPUT.PUT_LINE('Nombre NO ENCONTRADO ' || VARTEXTO);
    ELSE
        DBMS_OUTPUT.PUT_LINE('Nombre completo (funcion): ' || VARTEXTO);
    END IF;

    VARTEXTO := pkg_funciones_usuarios.fn_usuario_nombre(-1, VARERROR);
    IF VARERROR THEN
        DBMS_OUTPUT.PUT_LINE('Nombre NO ENCONTRADO ' || VARTEXTO);
    ELSE
        DBMS_OUTPUT.PUT_LINE('Nombre completo (funcion): ' || VARTEXTO);
    END IF;

    DBMS_OUTPUT.PUT_LINE('Listado de usuarios:');
    DECLARE
        VARCURSOR SYS_REFCURSOR;
        VARID usuario.id_usuario%TYPE;
        VARNOMBRE usuario.nombre%TYPE;
        VARCORREO usuario.correo%TYPE;
        VARFECHA usuario.fecha_registro%TYPE;
    BEGIN
        pkg_usuario.sp_usuario_listar(VARCURSOR);
        LOOP
            FETCH VARCURSOR INTO VARID, VARNOMBRE, VARCORREO, VARFECHA;
            EXIT WHEN VARCURSOR%NOTFOUND;
            DBMS_OUTPUT.PUT_LINE(VARID || ' | ' || VARNOMBRE || ' | ' || VARCORREO || ' | ' || VARFECHA);
        END LOOP;
        CLOSE VARCURSOR;
    END;

    pkg_usuario.sp_usuario_eliminar(VARIDUSUARIO);
    DBMS_OUTPUT.PUT_LINE('Usuario eliminado');
END;
/

-- PRUEBA 3: USUARIO_ROL (asignar, listar, cambiar, quitar, funcion)
DECLARE
    VARIDUSUARIO usuario.id_usuario%TYPE;
    VARIDROL     rol.id_rol%TYPE;
    VARIDCLIENTE rol.id_rol%TYPE;
BEGIN
    DBMS_OUTPUT.PUT_LINE('=== 3. USUARIO_ROL ===');
    -- Datos de apoyo: un usuario y un rol de prueba
    pkg_usuario.sp_usuario_insertar('Usuario Prueba Rol', 'prueba_rol@ejemplo.com', 'clave_cifrada', VARIDUSUARIO);
    pkg_rol.sp_rol_insertar('ROL_PRUEBA', VARIDROL);
    SELECT id_rol INTO VARIDCLIENTE FROM rol WHERE nombre_rol = 'CLIENTE';

    pkg_usuario_rol.sp_usuario_rol_insertar(VARIDUSUARIO, VARIDCLIENTE);
    DBMS_OUTPUT.PUT_LINE('Roles del usuario de prueba:');
    DECLARE
        VARCURSOR SYS_REFCURSOR;
        VARIDROL usuario_rol.id_rol%TYPE;
        VARNOMROL rol.nombre_rol%TYPE;
    BEGIN
        pkg_usuario_rol.sp_usuario_rol_listar_usuario(VARIDUSUARIO, VARCURSOR);
        LOOP
            FETCH VARCURSOR INTO VARIDROL, VARNOMROL;
            EXIT WHEN VARCURSOR%NOTFOUND;
            DBMS_OUTPUT.PUT_LINE(VARIDROL || ' | ' || VARNOMROL);
        END LOOP;
        CLOSE VARCURSOR;
    END;

    DBMS_OUTPUT.PUT_LINE('Es CLIENTE (1 = si): ' || pkg_funciones_usuarios.fn_usuario_tiene_rol(VARIDUSUARIO, 'CLIENTE'));
    DBMS_OUTPUT.PUT_LINE('Es ADMIN (0 = no): '   || pkg_funciones_usuarios.fn_usuario_tiene_rol(VARIDUSUARIO, 'ADMIN'));

    -- Cambia CLIENTE por el rol de prueba
    pkg_usuario_rol.sp_usuario_rol_actualizar(VARIDUSUARIO, VARIDCLIENTE, VARIDROL);
    DBMS_OUTPUT.PUT_LINE('Todas las asignaciones:');
    DECLARE
        VARCURSOR SYS_REFCURSOR;
        VARIDUSU usuario_rol.id_usuario%TYPE;
        VARNOMBRE usuario.nombre%TYPE;
        VARIDROL usuario_rol.id_rol%TYPE;
        VARNOMROL rol.nombre_rol%TYPE;
    BEGIN
        pkg_usuario_rol.sp_usuario_rol_listar(VARCURSOR);
        LOOP
            FETCH VARCURSOR INTO VARIDUSU, VARNOMBRE, VARIDROL, VARNOMROL;
            EXIT WHEN VARCURSOR%NOTFOUND;
            DBMS_OUTPUT.PUT_LINE(VARIDUSU || ' | ' || VARNOMBRE || ' | ' || VARIDROL || ' | ' || VARNOMROL);
        END LOOP;
        CLOSE VARCURSOR;
    END;

    -- Limpieza
    pkg_usuario_rol.sp_usuario_rol_eliminar(VARIDUSUARIO, VARIDROL);
    pkg_usuario.sp_usuario_eliminar(VARIDUSUARIO);
    pkg_rol.sp_rol_eliminar(VARIDROL);
    DBMS_OUTPUT.PUT_LINE('Asignacion eliminada');
END;
/

-- PRUEBA 4: DIRECCION_ENVIO (insertar, actualizar, obtener, listar, funciones, eliminar)
DECLARE
    VARIDUSUARIO usuario.id_usuario%TYPE;
    VARIDDIR     direccion_envio.id_direccion%TYPE;
    VARIDDUENO   direccion_envio.id_usuario%TYPE;
    VARPROV      direccion_envio.provincia%TYPE;
    VARCANT      direccion_envio.canton%TYPE;
    VARDIST      direccion_envio.distrito%TYPE;
    VARSENAS     direccion_envio.senas_exactas%TYPE;
    VARCP        direccion_envio.codigo_postal%TYPE;
    VARTEXTO     VARCHAR2(500);
    VARERROR     BOOLEAN;
BEGIN
    DBMS_OUTPUT.PUT_LINE('=== 4. DIRECCION_ENVIO ===');
    pkg_usuario.sp_usuario_insertar('Usuario Prueba Dir', 'prueba_dir@ejemplo.com', 'clave_cifrada', VARIDUSUARIO);

    pkg_direccion_envio.sp_direccion_insertar(VARIDUSUARIO, 'Heredia', 'Heredia', 'Mercedes', 'Casa de prueba', '40101', VARIDDIR);
    DBMS_OUTPUT.PUT_LINE('Direccion creada con id: ' || VARIDDIR);

    pkg_direccion_envio.sp_direccion_actualizar(VARIDDIR, 'Heredia', 'Barva', 'San Pedro', 'Casa de prueba editada', '40201');

    pkg_direccion_envio.sp_direccion_obtener(VARIDDIR, VARIDDUENO, VARPROV, VARCANT, VARDIST, VARSENAS, VARCP);
    DBMS_OUTPUT.PUT_LINE('Direccion obtenida (OUT): ' || VARPROV || ' | ' || VARCANT || ' | ' || VARDIST || ' | ' || VARSENAS || ' | ' || VARCP);

    -- Id que no existe: debe devolver N/A
    pkg_direccion_envio.sp_direccion_obtener(-1, VARIDDUENO, VARPROV, VARCANT, VARDIST, VARSENAS, VARCP);
    DBMS_OUTPUT.PUT_LINE('Direccion inexistente (OUT): ' || VARPROV);

    DBMS_OUTPUT.PUT_LINE('Cantidad de direcciones del usuario: ' || pkg_funciones_usuarios.fn_direccion_cantidad(VARIDUSUARIO));

    VARTEXTO := pkg_funciones_usuarios.fn_direccion_completa(VARIDDIR, VARERROR);
    IF VARERROR THEN
        DBMS_OUTPUT.PUT_LINE('Direccion NO ENCONTRADA ' || VARTEXTO);
    ELSE
        DBMS_OUTPUT.PUT_LINE('Direccion completa (funcion): ' || VARTEXTO);
    END IF;

    DBMS_OUTPUT.PUT_LINE('Direcciones del usuario:');
    DECLARE
        VARCURSOR SYS_REFCURSOR;
        VARID direccion_envio.id_direccion%TYPE;
        VARPROV direccion_envio.provincia%TYPE;
        VARCANT direccion_envio.canton%TYPE;
        VARDIST direccion_envio.distrito%TYPE;
        VARSENAS direccion_envio.senas_exactas%TYPE;
        VARCP direccion_envio.codigo_postal%TYPE;
    BEGIN
        pkg_direccion_envio.sp_direccion_listar_usuario(VARIDUSUARIO, VARCURSOR);
        LOOP
            FETCH VARCURSOR INTO VARID, VARPROV, VARCANT, VARDIST, VARSENAS, VARCP;
            EXIT WHEN VARCURSOR%NOTFOUND;
            DBMS_OUTPUT.PUT_LINE(VARID || ' | ' || VARPROV || ' | ' || VARCANT || ' | ' || VARDIST || ' | ' || VARSENAS || ' | ' || VARCP);
        END LOOP;
        CLOSE VARCURSOR;
    END;

    DBMS_OUTPUT.PUT_LINE('Todas las direcciones:');
    DECLARE
        VARCURSOR SYS_REFCURSOR;
        VARID direccion_envio.id_direccion%TYPE;
        VARIDUSU direccion_envio.id_usuario%TYPE;
        VARPROV direccion_envio.provincia%TYPE;
        VARCANT direccion_envio.canton%TYPE;
        VARDIST direccion_envio.distrito%TYPE;
        VARSENAS direccion_envio.senas_exactas%TYPE;
        VARCP direccion_envio.codigo_postal%TYPE;
    BEGIN
        pkg_direccion_envio.sp_direccion_listar(VARCURSOR);
        LOOP
            FETCH VARCURSOR INTO VARID, VARIDUSU, VARPROV, VARCANT, VARDIST, VARSENAS, VARCP;
            EXIT WHEN VARCURSOR%NOTFOUND;
            DBMS_OUTPUT.PUT_LINE(VARID || ' | ' || VARIDUSU || ' | ' || VARPROV || ' | ' || VARCANT || ' | ' || VARDIST || ' | ' || VARSENAS || ' | ' || VARCP);
        END LOOP;
        CLOSE VARCURSOR;
    END;

    -- Limpieza
    pkg_direccion_envio.sp_direccion_eliminar(VARIDDIR);
    pkg_usuario.sp_usuario_eliminar(VARIDUSUARIO);
    DBMS_OUTPUT.PUT_LINE('Direccion eliminada');
END;
/

-- PRUEBA 5: FACTURA (generar, insertar, actualizar, obtener, listar, IVA); pedido de apoyo con SQL directo
DECLARE
    VARIDUSUARIO usuario.id_usuario%TYPE;
    VARIDDIR     direccion_envio.id_direccion%TYPE;
    VARIDESTADO  estado_pedido.id_estado%TYPE;
    VARIDPEDIDO  pedido.id_pedido%TYPE;
    VARIDFACTURA factura.id_factura%TYPE;
    VARPEDIDO    factura.id_pedido%TYPE;
    VARFECHA     factura.fecha_emision%TYPE;
    VARSUB       factura.subtotal%TYPE;
    VARIMP       factura.impuesto%TYPE;
    VARTOTAL     factura.monto_total%TYPE;
BEGIN
    DBMS_OUTPUT.PUT_LINE('=== 5. FACTURA ===');
    -- Datos de apoyo: usuario, direccion y pedido de prueba
    pkg_usuario.sp_usuario_insertar('Usuario Prueba Factura', 'prueba_fac@ejemplo.com', 'clave_cifrada', VARIDUSUARIO);
    pkg_direccion_envio.sp_direccion_insertar(VARIDUSUARIO, 'San Jose', 'Escazu', 'San Rafael', 'Oficina de prueba', '10203', VARIDDIR);
    SELECT id_estado INTO VARIDESTADO FROM estado_pedido WHERE nombre_estado = 'Pendiente';
    INSERT INTO pedido (id_pedido, id_usuario, id_estado, id_direccion, monto_total)
    VALUES (seq_pedido.NEXTVAL, VARIDUSUARIO, VARIDESTADO, VARIDDIR, 20000);
    SELECT seq_pedido.CURRVAL INTO VARIDPEDIDO FROM dual;
    DBMS_OUTPUT.PUT_LINE('Pedido de prueba con id: ' || VARIDPEDIDO || ' (monto 20000)');

    DBMS_OUTPUT.PUT_LINE('IVA de 20000 (debe ser 2600): ' || pkg_funciones_usuarios.fn_calcular_iva(20000));

    pkg_factura.sp_factura_generar(VARIDPEDIDO, VARIDFACTURA);
    DBMS_OUTPUT.PUT_LINE('Factura generada con id: ' || VARIDFACTURA);

    pkg_factura.sp_factura_obtener(VARIDFACTURA, VARPEDIDO, VARFECHA, VARSUB, VARIMP, VARTOTAL);
    DBMS_OUTPUT.PUT_LINE('Factura obtenida (OUT): pedido ' || VARPEDIDO || ' | subtotal ' || VARSUB || ' | impuesto ' || VARIMP || ' | total ' || VARTOTAL);

    -- Pedido que no existe: la factura queda en NULL
    pkg_factura.sp_factura_generar(-1, VARIDFACTURA);
    IF VARIDFACTURA IS NULL THEN
        DBMS_OUTPUT.PUT_LINE('Pedido inexistente: no se genero factura');
    END IF;

    -- Factura que no existe: los datos de salida quedan en NULL
    pkg_factura.sp_factura_obtener(-1, VARPEDIDO, VARFECHA, VARSUB, VARIMP, VARTOTAL);
    IF VARPEDIDO IS NULL THEN
        DBMS_OUTPUT.PUT_LINE('Factura inexistente: datos de salida en NULL');
    END IF;

    -- Hay una factura por pedido: se elimina la generada y se inserta una manual
    SELECT id_factura INTO VARIDFACTURA FROM factura WHERE id_pedido = VARIDPEDIDO;
    pkg_factura.sp_factura_eliminar(VARIDFACTURA);
    pkg_factura.sp_factura_insertar(VARIDPEDIDO, 20000, 2600, 22600, VARIDFACTURA);
    DBMS_OUTPUT.PUT_LINE('Factura insertada con id: ' || VARIDFACTURA);

    pkg_factura.sp_factura_actualizar(VARIDFACTURA, 20000, 2600, 22600);

    DBMS_OUTPUT.PUT_LINE('Facturas del usuario:');
    DECLARE
        VARCURSOR SYS_REFCURSOR;
        VARID factura.id_factura%TYPE;
        VARPEDIDO factura.id_pedido%TYPE;
        VARFECHA factura.fecha_emision%TYPE;
        VARSUB factura.subtotal%TYPE;
        VARIMP factura.impuesto%TYPE;
        VARTOTAL factura.monto_total%TYPE;
    BEGIN
        pkg_factura.sp_factura_listar_usuario(VARIDUSUARIO, VARCURSOR);
        LOOP
            FETCH VARCURSOR INTO VARID, VARPEDIDO, VARFECHA, VARSUB, VARIMP, VARTOTAL;
            EXIT WHEN VARCURSOR%NOTFOUND;
            DBMS_OUTPUT.PUT_LINE(VARID || ' | ' || VARPEDIDO || ' | ' || VARFECHA || ' | ' || VARSUB || ' | ' || VARIMP || ' | ' || VARTOTAL);
        END LOOP;
        CLOSE VARCURSOR;
    END;

    DBMS_OUTPUT.PUT_LINE('Todas las facturas:');
    DECLARE
        VARCURSOR SYS_REFCURSOR;
        VARID factura.id_factura%TYPE;
        VARPEDIDO factura.id_pedido%TYPE;
        VARFECHA factura.fecha_emision%TYPE;
        VARSUB factura.subtotal%TYPE;
        VARIMP factura.impuesto%TYPE;
        VARTOTAL factura.monto_total%TYPE;
    BEGIN
        pkg_factura.sp_factura_listar(VARCURSOR);
        LOOP
            FETCH VARCURSOR INTO VARID, VARPEDIDO, VARFECHA, VARSUB, VARIMP, VARTOTAL;
            EXIT WHEN VARCURSOR%NOTFOUND;
            DBMS_OUTPUT.PUT_LINE(VARID || ' | ' || VARPEDIDO || ' | ' || VARFECHA || ' | ' || VARSUB || ' | ' || VARIMP || ' | ' || VARTOTAL);
        END LOOP;
        CLOSE VARCURSOR;
    END;

    -- Limpieza
    pkg_factura.sp_factura_eliminar(VARIDFACTURA);
    EXECUTE IMMEDIATE 'ALTER TRIGGER trg_pedido_bd DISABLE';   -- el pedido puede estar Pagado: se apaga el trigger solo para limpiar
    DELETE FROM pedido WHERE id_pedido = VARIDPEDIDO;
    EXECUTE IMMEDIATE 'ALTER TRIGGER trg_pedido_bd ENABLE';   -- se vuelve a encender
    COMMIT;
    pkg_direccion_envio.sp_direccion_eliminar(VARIDDIR);
    pkg_usuario.sp_usuario_eliminar(VARIDUSUARIO);
    DBMS_OUTPUT.PUT_LINE('Factura y datos de apoyo eliminados');
END;
/

-- PRUEBA 6: MENSAJE_CONTACTO (insertar, actualizar, obtener, listar, eliminar)
DECLARE
    VARIDMSJ  mensaje_contacto.id_mensaje%TYPE;
    VARNOMBRE mensaje_contacto.nombre_remitente%TYPE;
    VARCORREO mensaje_contacto.correo_remitente%TYPE;
    VARASUNTO mensaje_contacto.asunto%TYPE;
    VARMSJ    mensaje_contacto.mensaje%TYPE;
    VARFECHA  mensaje_contacto.fecha_envio%TYPE;
BEGIN
    DBMS_OUTPUT.PUT_LINE('=== 6. MENSAJE_CONTACTO ===');
    pkg_mensaje_contacto.sp_mensaje_insertar('Visitante Prueba', 'visitante@ejemplo.com', 'Consulta', 'Hola, quiero cotizar un cuadro.', VARIDMSJ);
    DBMS_OUTPUT.PUT_LINE('Mensaje creado con id: ' || VARIDMSJ);

    pkg_mensaje_contacto.sp_mensaje_actualizar(VARIDMSJ, 'Visitante Prueba', 'visitante@ejemplo.com', 'Consulta editada', 'Hola, quiero cotizar dos cuadros.');

    pkg_mensaje_contacto.sp_mensaje_obtener(VARIDMSJ, VARNOMBRE, VARCORREO, VARASUNTO, VARMSJ, VARFECHA);
    DBMS_OUTPUT.PUT_LINE('Mensaje obtenido (OUT): ' || VARNOMBRE || ' | ' || VARCORREO || ' | ' || VARASUNTO || ' | ' || VARMSJ);

    -- Id que no existe: debe devolver N/A
    pkg_mensaje_contacto.sp_mensaje_obtener(-1, VARNOMBRE, VARCORREO, VARASUNTO, VARMSJ, VARFECHA);
    DBMS_OUTPUT.PUT_LINE('Mensaje inexistente (OUT): ' || VARASUNTO);

    DBMS_OUTPUT.PUT_LINE('Listado de mensajes:');
    DECLARE
        VARCURSOR SYS_REFCURSOR;
        VARID mensaje_contacto.id_mensaje%TYPE;
        VARNOMBRE mensaje_contacto.nombre_remitente%TYPE;
        VARCORREO mensaje_contacto.correo_remitente%TYPE;
        VARASUNTO mensaje_contacto.asunto%TYPE;
        VARMSJ mensaje_contacto.mensaje%TYPE;
        VARFECHA mensaje_contacto.fecha_envio%TYPE;
    BEGIN
        pkg_mensaje_contacto.sp_mensaje_listar(VARCURSOR);
        LOOP
            FETCH VARCURSOR INTO VARID, VARNOMBRE, VARCORREO, VARASUNTO, VARMSJ, VARFECHA;
            EXIT WHEN VARCURSOR%NOTFOUND;
            DBMS_OUTPUT.PUT_LINE(VARID || ' | ' || VARNOMBRE || ' | ' || VARCORREO || ' | ' || VARASUNTO || ' | ' || VARMSJ || ' | ' || VARFECHA);
        END LOOP;
        CLOSE VARCURSOR;
    END;

    pkg_mensaje_contacto.sp_mensaje_eliminar(VARIDMSJ);
    DBMS_OUTPUT.PUT_LINE('Mensaje eliminado');
END;
/

-- PRUEBA 7: REPORTES con cursores (usan los datos semilla)
BEGIN
    DBMS_OUTPUT.PUT_LINE('=== 7. REPORTE: usuarios con su rol ===');
    pkg_reportes_usuarios.sp_reporte_usuarios_roles;
    DBMS_OUTPUT.PUT_LINE('=== 7. REPORTE: usuarios sin direccion ===');
    pkg_reportes_usuarios.sp_reporte_usuarios_sin_dir;
    DBMS_OUTPUT.PUT_LINE('=== 7. REPORTE: total facturado por cliente ===');
    pkg_reportes_usuarios.sp_reporte_total_facturado;
END;
/

-- PRUEBA 8: VISTAS
SELECT * FROM v_usuarios_roles;
SELECT * FROM v_direcciones_usuario;
SELECT * FROM v_facturas_detalle;
SELECT * FROM v_mensajes_contacto;

-- FIN: estas consultas deben devolver 0 (las pruebas se limpiaron solas)
SELECT COUNT(*) AS usuarios_de_prueba FROM usuario WHERE correo LIKE 'prueba%@ejemplo.com';
SELECT COUNT(*) AS roles_de_prueba    FROM rol WHERE nombre_rol LIKE 'ROL_PRUEBA%';
SELECT COUNT(*) AS mensajes_de_prueba FROM mensaje_contacto WHERE correo_remitente = 'visitante@ejemplo.com';
