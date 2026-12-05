SET SERVEROUTPUT ON;

-- Opcional: pedidos de ejemplo creados con los procedimientos de Compra (correr despues de las pruebas 08, 09 y 10)
DECLARE
    VARU1          NUMBER;
    VARU2          NUMBER;
    VARDIR1        NUMBER;
    VARDIR2        NUMBER;
    VARP           NUMBER;
    VARL           NUMBER;
    VARFACT        NUMBER;
    VARCONT        NUMBER;
    VARE_PAGADO    NUMBER;
    VARE_PREP      NUMBER;
    VARE_ENV       NUMBER;
    VARE_ENT       NUMBER;
    VARE_CANC      NUMBER;
BEGIN
    -- No se duplica: si ya hay pedidos no se crea nada
    SELECT COUNT(*) INTO VARCONT FROM pedido;
    IF VARCONT > 0 THEN
        DBMS_OUTPUT.PUT_LINE('Ya existen pedidos: no se crean datos de demostracion');
        RETURN;
    END IF;

    SELECT id_usuario INTO VARU1 FROM usuario WHERE correo = 'cliente1@ejemplo.com';
    SELECT id_usuario INTO VARU2 FROM usuario WHERE correo = 'cliente2@ejemplo.com';
    SELECT MIN(id_direccion) INTO VARDIR1 FROM direccion_envio WHERE id_usuario = VARU1;
    SELECT MIN(id_direccion) INTO VARDIR2 FROM direccion_envio WHERE id_usuario = VARU2;
    IF VARDIR1 IS NULL OR VARDIR2 IS NULL THEN
        DBMS_OUTPUT.PUT_LINE('cliente1 y cliente2 necesitan una direccion de envio');
        RETURN;
    END IF;

    VARE_PAGADO := pkg_funciones_compra.fn_estado_id('Pagado');
    VARE_PREP   := pkg_funciones_compra.fn_estado_id('En preparacion');
    VARE_ENV    := pkg_funciones_compra.fn_estado_id('Enviado');
    VARE_ENT    := pkg_funciones_compra.fn_estado_id('Entregado');
    VARE_CANC   := pkg_funciones_compra.fn_estado_id('Cancelado');

    -- Pedido 1 (cliente1): cuadro y copa, recorre todo el flujo hasta Entregado
    pkg_pedido.sp_insertar_pedido(VARU1, VARDIR1, VARP);
    pkg_detalle_pedido.sp_agregar_detalle(VARP, 1, 1, 1, 2, 'Feliz aniversario Ana', VARL);
    pkg_detalle_pedido.sp_agregar_detalle(VARP, 5, 1, 3, 2, 'Luis y Sofia', VARL);
    pkg_pedido.sp_cambiar_estado_pedido(VARP, VARE_PAGADO, VARFACT);
    pkg_pedido.sp_cambiar_estado_pedido(VARP, VARE_PREP, VARFACT);
    pkg_pedido.sp_cambiar_estado_pedido(VARP, VARE_ENV, VARFACT);
    pkg_pedido.sp_cambiar_estado_pedido(VARP, VARE_ENT, VARFACT);

    -- Pedido 2 (cliente1): llaveros, queda Pagado
    pkg_pedido.sp_insertar_pedido(VARU1, VARDIR1, VARP);
    pkg_detalle_pedido.sp_agregar_detalle(VARP, 4, 1, 2, 3, 'Familia Rodriguez', VARL);
    pkg_pedido.sp_cambiar_estado_pedido(VARP, VARE_PAGADO, VARFACT);

    -- Pedido 3 (cliente2): portarretratos, queda Pendiente
    pkg_pedido.sp_insertar_pedido(VARU2, VARDIR2, VARP);
    pkg_detalle_pedido.sp_agregar_detalle(VARP, 6, 2, 1, 1, 'Carlos y Elena 2026', VARL);

    -- Pedido 4 (cliente2): caja de recuerdos, Pagado y luego Cancelado
    pkg_pedido.sp_insertar_pedido(VARU2, VARDIR2, VARP);
    pkg_detalle_pedido.sp_agregar_detalle(VARP, 2, 1, 1, 1, NULL, VARL);
    pkg_pedido.sp_cambiar_estado_pedido(VARP, VARE_PAGADO, VARFACT);
    pkg_pedido.sp_cambiar_estado_pedido(VARP, VARE_CANC, VARFACT);

    DBMS_OUTPUT.PUT_LINE('Datos de demostracion creados: 4 pedidos y 3 facturas');
END;
/
