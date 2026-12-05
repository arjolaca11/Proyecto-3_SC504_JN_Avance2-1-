SET SERVEROUTPUT ON;

-- Sesion sin DML paralelo (evita ORA-12860 en la conexion _high); el ROLLBACK evita ORA-12841
ROLLBACK;
ALTER SESSION DISABLE PARALLEL DML;

-- Limpieza previa (por si una corrida anterior se interrumpio a la mitad)
DELETE FROM factura WHERE id_pedido IN (
    SELECT pe.id_pedido FROM pedido pe JOIN direccion_envio d ON d.id_direccion = pe.id_direccion
     WHERE d.senas_exactas LIKE 'ZZ_PRUEBA%');
DELETE FROM detalle_pedido WHERE id_pedido IN (
    SELECT pe.id_pedido FROM pedido pe JOIN direccion_envio d ON d.id_direccion = pe.id_direccion
     WHERE d.senas_exactas LIKE 'ZZ_PRUEBA%');
-- trg_pedido_bd solo deja borrar pedidos Pendiente/Cancelado: se apaga un momento para limpiar restos de cualquier estado
ALTER TRIGGER trg_pedido_bd DISABLE;
DELETE FROM pedido WHERE id_direccion IN (SELECT id_direccion FROM direccion_envio WHERE senas_exactas LIKE 'ZZ_PRUEBA%');
ALTER TRIGGER trg_pedido_bd ENABLE;
DELETE FROM direccion_envio WHERE senas_exactas LIKE 'ZZ_PRUEBA%';
DELETE FROM estado_pedido WHERE nombre_estado LIKE 'ZZ_PRUEBA%';
COMMIT;

DECLARE
    VARU1         NUMBER;   -- cliente1
    VARU2         NUMBER;   -- otro usuario
    VARDIR1       NUMBER;   -- direccion de cliente1
    VARDIR2       NUMBER;   -- direccion del otro usuario
    VARP1         NUMBER;
    VARP2         NUMBER;
    VARP3         NUMBER;
    VARP4         NUMBER;
    VARL1         NUMBER;
    VARL2         NUMBER;
    VARIDEST      NUMBER;
    VARE_PEND     NUMBER;
    VARE_PAGADO   NUMBER;
    VARE_PREP     NUMBER;
    VARE_ENV      NUMBER;
    VARE_ENT      NUMBER;
    VARE_CANC     NUMBER;
    VARFACT       NUMBER;
    VARFACT4      NUMBER;
    VARFACT_X     NUMBER;
    VARPRECIO1    NUMBER;
    VARPRECIO2    NUMBER;
    VARCURSOR     SYS_REFCURSOR;
    VARCONT       NUMBER;
    VARCONT2      NUMBER;
    VARENCONTRADO BOOLEAN;
    VARFALLOS     NUMBER := 0;
    VARSUBTOTAL   NUMBER;
    VARMONTOFAC   NUMBER;

    -- salida de sp_obtener_pedido
    VARO_USU      NUMBER;
    VARO_EST      NUMBER;
    VARO_NOMEST   VARCHAR2(100);
    VARO_DIR      NUMBER;
    VARO_FECHA    DATE;
    VARO_MONTO    NUMBER;

    -- columnas de los listados de pedidos (13)
    VARQ_ID       NUMBER;
    VARQ_USU      NUMBER;
    VARQ_NOM      VARCHAR2(200);
    VARQ_COR      VARCHAR2(200);
    VARQ_IDE      NUMBER;
    VARQ_NOMEST   VARCHAR2(100);
    VARQ_IDD      NUMBER;
    VARQ_PRO      VARCHAR2(100);
    VARQ_CAN      VARCHAR2(100);
    VARQ_DIS      VARCHAR2(100);
    VARQ_FEC      DATE;
    VARQ_MON      NUMBER;
    VARQ_LIN      NUMBER;

    -- columnas del listado de detalles (12)
    VARD_ID       NUMBER;
    VARD_PED      NUMBER;
    VARD_PRO      NUMBER;
    VARD_NOMPRO   VARCHAR2(200);
    VARD_TAM      NUMBER;
    VARD_DESTAM   VARCHAR2(200);
    VARD_MAT      NUMBER;
    VARD_NOMMAT   VARCHAR2(200);
    VARD_CANT     NUMBER;
    VARD_PRECIO   NUMBER;
    VARD_SUB      NUMBER;
    VARD_TEXTO    VARCHAR2(600);

    -- columnas de los reportes (4)
    VARR_ID       NUMBER;
    VARR_NOM      VARCHAR2(200);
    VARR_NUM1     NUMBER;
    VARR_NUM2     NUMBER;

    PROCEDURE verificar (p_prueba IN VARCHAR2, p_ok IN BOOLEAN) IS
    BEGIN
        IF p_ok THEN
            DBMS_OUTPUT.PUT_LINE('   [OK]    ' || p_prueba);
        ELSE
            VARFALLOS := VARFALLOS + 1;
            DBMS_OUTPUT.PUT_LINE('   [FALLO] ' || p_prueba);
        END IF;
    END;

    -- Para pruebas que deben fallar: p_obtenido es 0 si no hubo error o el SQLCODE capturado
    PROCEDURE fallo_esperado (p_prueba IN VARCHAR2, p_esperado IN NUMBER, p_obtenido IN NUMBER) IS
    BEGIN
        verificar(p_prueba || ' -> ORA' || TO_CHAR(p_esperado), p_obtenido = p_esperado);
    END;

    PROCEDURE leer_pedido (p_id IN NUMBER) IS
    BEGIN
        pkg_pedido.sp_obtener_pedido(p_id, VARO_USU, VARO_EST, VARO_NOMEST, VARO_DIR, VARO_FECHA, VARO_MONTO);
    END;

    -- Recorre un cursor de pedidos: cuenta filas y dice si aparece el pedido buscado
    PROCEDURE recorrer_pedidos (p_cursor IN OUT SYS_REFCURSOR, p_buscado IN NUMBER,
                                p_total OUT NUMBER, p_encontrado OUT BOOLEAN) IS
    BEGIN
        p_total := 0;
        p_encontrado := FALSE;
        LOOP
            FETCH p_cursor INTO VARQ_ID, VARQ_USU, VARQ_NOM, VARQ_COR, VARQ_IDE, VARQ_NOMEST, VARQ_IDD,
                                VARQ_PRO, VARQ_CAN, VARQ_DIS, VARQ_FEC, VARQ_MON, VARQ_LIN;
            EXIT WHEN p_cursor%NOTFOUND;
            p_total := p_total + 1;
            IF VARQ_ID = p_buscado THEN
                p_encontrado := TRUE;
            END IF;
        END LOOP;
        CLOSE p_cursor;
    END;
BEGIN
    DBMS_OUTPUT.PUT_LINE('=== 0. PREPARACION ===');
    SELECT id_usuario INTO VARU1 FROM usuario WHERE correo = 'cliente1@ejemplo.com';
    SELECT MIN(id_usuario) INTO VARU2 FROM usuario WHERE id_usuario <> VARU1;
    pkg_direccion_envio.sp_direccion_insertar(VARU1, 'ZZ', 'ZZ', 'ZZ', 'ZZ_PRUEBA direccion del cliente', NULL, VARDIR1);
    pkg_direccion_envio.sp_direccion_insertar(VARU2, 'ZZ', 'ZZ', 'ZZ', 'ZZ_PRUEBA direccion de otro usuario', NULL, VARDIR2);
    VARE_PEND   := pkg_funciones_compra.fn_estado_id('Pendiente');
    VARE_PAGADO := pkg_funciones_compra.fn_estado_id('Pagado');
    VARE_PREP   := pkg_funciones_compra.fn_estado_id('En preparacion');
    VARE_ENV    := pkg_funciones_compra.fn_estado_id('Enviado');
    VARE_ENT    := pkg_funciones_compra.fn_estado_id('Entregado');
    VARE_CANC   := pkg_funciones_compra.fn_estado_id('Cancelado');
    VARPRECIO1  := pkg_funciones_catalogo.fn_precio_final(1, 1);   -- Cuadro grabado, Pequeno
    VARPRECIO2  := pkg_funciones_catalogo.fn_precio_final(1, 2);   -- Cuadro grabado, Mediano
    verificar('usuarios y direcciones de prueba creados', VARU1 IS NOT NULL AND VARU2 IS NOT NULL AND VARDIR1 IS NOT NULL AND VARDIR2 IS NOT NULL);
    verificar('los 6 estados base existen', VARE_PEND IS NOT NULL AND VARE_PAGADO IS NOT NULL AND VARE_PREP IS NOT NULL
                                           AND VARE_ENV IS NOT NULL AND VARE_ENT IS NOT NULL AND VARE_CANC IS NOT NULL);
    verificar('variantes de la semilla: 1/1/1 y 1/2/4 validas, 4/3/1 no',
              pkg_funciones_catalogo.fn_existe_variante(1, 1, 1) = 1 AND pkg_funciones_catalogo.fn_existe_variante(1, 2, 4) = 1 AND pkg_funciones_catalogo.fn_existe_variante(4, 3, 1) = 0);
    verificar('precios de la semilla calculados (' || VARPRECIO1 || ' y ' || VARPRECIO2 || ')',
              VARPRECIO1 IS NOT NULL AND VARPRECIO2 IS NOT NULL);

    DBMS_OUTPUT.PUT_LINE('=== 1. FUNCIONES ===');
    verificar('fn_estado_id de un estado que no existe es NULL', pkg_funciones_compra.fn_estado_id('No existe este estado') IS NULL);
    verificar('fn_texto_valido: NULL es valido', pkg_funciones_compra.fn_texto_valido(NULL) = 1);
    verificar('fn_texto_valido: texto normal es valido', pkg_funciones_compra.fn_texto_valido('Para Maria, con carino (2026)!') = 1);
    verificar('fn_texto_valido: con < es invalido', pkg_funciones_compra.fn_texto_valido('hola <b>') = 0);
    verificar('fn_texto_valido: con salto de linea es invalido', pkg_funciones_compra.fn_texto_valido('linea1' || CHR(10) || 'linea2') = 0);
    verificar('fn_texto_valido: 500 caracteres es valido', pkg_funciones_compra.fn_texto_valido(RPAD('x', 500, 'x')) = 1);
    verificar('fn_texto_valido: 501 caracteres es invalido', pkg_funciones_compra.fn_texto_valido(RPAD('x', 501, 'x')) = 0);
    verificar('fn_transicion_valida: Pendiente -> Pagado', pkg_funciones_compra.fn_transicion_valida('Pendiente', 'Pagado') = 1);
    verificar('fn_transicion_valida: Pendiente -> Enviado no', pkg_funciones_compra.fn_transicion_valida('Pendiente', 'Enviado') = 0);
    verificar('fn_transicion_valida: Pagado -> Pendiente no', pkg_funciones_compra.fn_transicion_valida('Pagado', 'Pendiente') = 0);
    verificar('fn_transicion_valida: Enviado -> Entregado', pkg_funciones_compra.fn_transicion_valida('Enviado', 'Entregado') = 1);
    verificar('fn_transicion_valida: Entregado -> Cancelado no', pkg_funciones_compra.fn_transicion_valida('Entregado', 'Cancelado') = 0);
    verificar('fn_direccion_es_de_usuario: direccion propia = 1', pkg_funciones_compra.fn_direccion_es_de_usuario(VARDIR1, VARU1) = 1);
    verificar('fn_direccion_es_de_usuario: direccion ajena = 0', pkg_funciones_compra.fn_direccion_es_de_usuario(VARDIR2, VARU1) = 0);
    verificar('fn_total_pedido de un pedido inexistente = 0', pkg_funciones_compra.fn_total_pedido(-1) = 0);

    DBMS_OUTPUT.PUT_LINE('=== 2. ESTADO_PEDIDO ===');
    pkg_estado_pedido.sp_insertar_estado_pedido('ZZ_PRUEBA Estado', VARIDEST);
    verificar('insertar estado devuelve id', VARIDEST IS NOT NULL);
    BEGIN
        pkg_estado_pedido.sp_insertar_estado_pedido('ZZ_PRUEBA Estado', VARCONT);
        fallo_esperado('estado duplicado', -20001, 0);
    EXCEPTION WHEN OTHERS THEN fallo_esperado('estado duplicado', -20001, SQLCODE);
    END;
    BEGIN
        pkg_estado_pedido.sp_insertar_estado_pedido('   ', VARCONT);
        fallo_esperado('estado sin nombre', -20005, 0);
    EXCEPTION WHEN OTHERS THEN fallo_esperado('estado sin nombre', -20005, SQLCODE);
    END;
    pkg_estado_pedido.sp_actualizar_estado_pedido(VARIDEST, 'ZZ_PRUEBA Estado editado');
    SELECT COUNT(*) INTO VARCONT FROM estado_pedido WHERE id_estado = VARIDEST AND nombre_estado = 'ZZ_PRUEBA Estado editado';
    verificar('actualizar estado cambia el nombre', VARCONT = 1);
    BEGIN
        pkg_estado_pedido.sp_actualizar_estado_pedido(VARE_PEND, 'Otro nombre');
        fallo_esperado('renombrar un estado base', -20006, 0);
    EXCEPTION WHEN OTHERS THEN fallo_esperado('renombrar un estado base', -20006, SQLCODE);
    END;
    BEGIN
        pkg_estado_pedido.sp_actualizar_estado_pedido(-1, 'ZZ_PRUEBA x');
        fallo_esperado('actualizar estado inexistente', -20002, 0);
    EXCEPTION WHEN OTHERS THEN fallo_esperado('actualizar estado inexistente', -20002, SQLCODE);
    END;
    pkg_estado_pedido.sp_listar_estados_pedido(VARCURSOR);
    VARCONT := 0;
    LOOP
        FETCH VARCURSOR INTO VARR_ID, VARR_NOM;
        EXIT WHEN VARCURSOR%NOTFOUND;
        VARCONT := VARCONT + 1;
    END LOOP;
    CLOSE VARCURSOR;
    DBMS_OUTPUT.PUT_LINE('   estados listados: ' || VARCONT);
    verificar('listar estados (6 base + 1 de prueba)', VARCONT >= 7);
    BEGIN
        pkg_estado_pedido.sp_eliminar_estado_pedido(VARE_CANC);
        fallo_esperado('eliminar un estado base', -20006, 0);
    EXCEPTION WHEN OTHERS THEN fallo_esperado('eliminar un estado base', -20006, SQLCODE);
    END;
    BEGIN
        pkg_estado_pedido.sp_eliminar_estado_pedido(-1);
        fallo_esperado('eliminar estado inexistente', -20002, 0);
    EXCEPTION WHEN OTHERS THEN fallo_esperado('eliminar estado inexistente', -20002, SQLCODE);
    END;
    pkg_estado_pedido.sp_eliminar_estado_pedido(VARIDEST);
    verificar('eliminar el estado de prueba', pkg_funciones_compra.fn_estado_id('ZZ_PRUEBA Estado editado') IS NULL);

    DBMS_OUTPUT.PUT_LINE('=== 3. PEDIDO ===');
    pkg_pedido.sp_insertar_pedido(VARU1, VARDIR1, VARP1);
    verificar('insertar pedido devuelve id', VARP1 IS NOT NULL);
    leer_pedido(VARP1);
    verificar('el pedido nace Pendiente, del usuario, con su direccion y monto 0',
              VARO_USU = VARU1 AND VARO_NOMEST = 'Pendiente' AND VARO_EST = VARE_PEND
              AND VARO_DIR = VARDIR1 AND VARO_MONTO = 0 AND VARO_FECHA IS NOT NULL);
    BEGIN
        pkg_pedido.sp_insertar_pedido(VARU1, VARDIR2, VARCONT);
        fallo_esperado('pedido con direccion de otro usuario', -20006, 0);
    EXCEPTION WHEN OTHERS THEN fallo_esperado('pedido con direccion de otro usuario', -20006, SQLCODE);
    END;
    BEGIN
        pkg_pedido.sp_insertar_pedido(-1, VARDIR1, VARCONT);
        fallo_esperado('pedido de un usuario inexistente', -20002, 0);
    EXCEPTION WHEN OTHERS THEN fallo_esperado('pedido de un usuario inexistente', -20002, SQLCODE);
    END;
    BEGIN
        pkg_pedido.sp_insertar_pedido(NULL, VARDIR1, VARCONT);
        fallo_esperado('pedido sin usuario', -20005, 0);
    EXCEPTION WHEN OTHERS THEN fallo_esperado('pedido sin usuario', -20005, SQLCODE);
    END;
    BEGIN
        leer_pedido(-1);
        fallo_esperado('obtener pedido inexistente', -20002, 0);
    EXCEPTION WHEN OTHERS THEN fallo_esperado('obtener pedido inexistente', -20002, SQLCODE);
    END;
    pkg_pedido.sp_listar_pedidos_usuario(VARU1, VARCURSOR);
    recorrer_pedidos(VARCURSOR, VARP1, VARCONT, VARENCONTRADO);
    verificar('listar pedidos del usuario incluye el nuevo', VARENCONTRADO);
    pkg_pedido.sp_listar_pedidos_usuario(VARU2, VARCURSOR);
    recorrer_pedidos(VARCURSOR, VARP1, VARCONT, VARENCONTRADO);
    verificar('listar pedidos de otro usuario NO incluye el nuevo', NOT VARENCONTRADO);
    pkg_pedido.sp_listar_pedidos_estado(VARE_PEND, VARCURSOR);
    recorrer_pedidos(VARCURSOR, VARP1, VARCONT, VARENCONTRADO);
    verificar('listar pedidos Pendiente incluye el nuevo', VARENCONTRADO);
    pkg_pedido.sp_listar_pedidos(VARCURSOR);
    recorrer_pedidos(VARCURSOR, VARP1, VARCONT, VARENCONTRADO);
    DBMS_OUTPUT.PUT_LINE('   pedidos listados: ' || VARCONT);
    verificar('listar todos los pedidos incluye el nuevo', VARENCONTRADO);
    BEGIN
        pkg_pedido.sp_cambiar_estado_pedido(VARP1, VARE_PAGADO, VARFACT_X);
        fallo_esperado('pagar un pedido sin productos', -20006, 0);
    EXCEPTION WHEN OTHERS THEN fallo_esperado('pagar un pedido sin productos', -20006, SQLCODE);
    END;

    DBMS_OUTPUT.PUT_LINE('=== 4. DETALLE (carrito) ===');
    pkg_detalle_pedido.sp_agregar_detalle(VARP1, 1, 1, 1, 2, 'ZZ_PRUEBA para Ana', VARL1);
    verificar('agregar linea devuelve id', VARL1 IS NOT NULL);
    leer_pedido(VARP1);
    verificar('monto = 2 x precio (' || VARO_MONTO || ')', VARO_MONTO = 2 * VARPRECIO1);
    pkg_detalle_pedido.sp_agregar_detalle(VARP1, 1, 2, 4, 1, 'ZZ_PRUEBA otra linea', VARL2);
    leer_pedido(VARP1);
    verificar('monto = 2 x precio1 + 1 x precio2 (' || VARO_MONTO || ')', VARO_MONTO = 2 * VARPRECIO1 + VARPRECIO2);
    pkg_detalle_pedido.sp_listar_detalles_pedido(VARP1, VARCURSOR);
    VARCONT := 0;
    VARENCONTRADO := FALSE;
    LOOP
        FETCH VARCURSOR INTO VARD_ID, VARD_PED, VARD_PRO, VARD_NOMPRO, VARD_TAM, VARD_DESTAM, VARD_MAT,
                             VARD_NOMMAT, VARD_CANT, VARD_PRECIO, VARD_SUB, VARD_TEXTO;
        EXIT WHEN VARCURSOR%NOTFOUND;
        VARCONT := VARCONT + 1;
        DBMS_OUTPUT.PUT_LINE('   linea ' || VARD_ID || ' | ' || VARD_NOMPRO || ' | ' || VARD_DESTAM || ' | ' ||
                             VARD_NOMMAT || ' | cant ' || VARD_CANT || ' | ' || VARD_PRECIO || ' | subtotal ' || VARD_SUB);
        IF VARD_ID = VARL1 AND VARD_PRECIO = VARPRECIO1 AND VARD_SUB = 2 * VARPRECIO1 THEN
            VARENCONTRADO := TRUE;
        END IF;
    END LOOP;
    CLOSE VARCURSOR;
    verificar('listar detalles = 2 lineas', VARCONT = 2);
    verificar('la linea guarda el precio de fn_precio_final y su subtotal', VARENCONTRADO);
    BEGIN
        pkg_detalle_pedido.sp_agregar_detalle(VARP1, 4, 3, 1, 1, NULL, VARCONT);
        fallo_esperado('variante inexistente (producto 4 con tamano 3)', -20006, 0);
    EXCEPTION WHEN OTHERS THEN fallo_esperado('variante inexistente (producto 4 con tamano 3)', -20006, SQLCODE);
    END;
    BEGIN
        pkg_detalle_pedido.sp_agregar_detalle(VARP1, 1, 1, 1, 0, NULL, VARCONT);
        fallo_esperado('cantidad cero', -20005, 0);
    EXCEPTION WHEN OTHERS THEN fallo_esperado('cantidad cero', -20005, SQLCODE);
    END;
    BEGIN
        pkg_detalle_pedido.sp_agregar_detalle(VARP1, 1, 1, 1, -3, NULL, VARCONT);
        fallo_esperado('cantidad negativa', -20005, 0);
    EXCEPTION WHEN OTHERS THEN fallo_esperado('cantidad negativa', -20005, SQLCODE);
    END;
    BEGIN
        pkg_detalle_pedido.sp_agregar_detalle(VARP1, 1, 1, 1, 1.5, NULL, VARCONT);
        fallo_esperado('cantidad con decimales', -20005, 0);
    EXCEPTION WHEN OTHERS THEN fallo_esperado('cantidad con decimales', -20005, SQLCODE);
    END;
    BEGIN
        pkg_detalle_pedido.sp_agregar_detalle(VARP1, 1, 1, 1, 1, 'ZZ_PRUEBA <script>', VARCONT);
        fallo_esperado('texto personalizado con < >', -20005, 0);
    EXCEPTION WHEN OTHERS THEN fallo_esperado('texto personalizado con < >', -20005, SQLCODE);
    END;
    BEGIN
        pkg_detalle_pedido.sp_agregar_detalle(-1, 1, 1, 1, 1, NULL, VARCONT);
        fallo_esperado('agregar linea a un pedido inexistente', -20002, 0);
    EXCEPTION WHEN OTHERS THEN fallo_esperado('agregar linea a un pedido inexistente', -20002, SQLCODE);
    END;
    pkg_detalle_pedido.sp_actualizar_detalle(VARL1, 3, 'ZZ_PRUEBA para Ana (editado)');
    leer_pedido(VARP1);
    verificar('actualizar cantidad a 3: monto = 3 x precio1 + precio2 (' || VARO_MONTO || ')', VARO_MONTO = 3 * VARPRECIO1 + VARPRECIO2);
    BEGIN
        pkg_detalle_pedido.sp_actualizar_detalle(VARL1, 0, NULL);
        fallo_esperado('actualizar con cantidad cero', -20005, 0);
    EXCEPTION WHEN OTHERS THEN fallo_esperado('actualizar con cantidad cero', -20005, SQLCODE);
    END;
    BEGIN
        pkg_detalle_pedido.sp_actualizar_detalle(-1, 1, NULL);
        fallo_esperado('actualizar linea inexistente', -20002, 0);
    EXCEPTION WHEN OTHERS THEN fallo_esperado('actualizar linea inexistente', -20002, SQLCODE);
    END;
    pkg_detalle_pedido.sp_eliminar_detalle(VARL2);
    leer_pedido(VARP1);
    verificar('eliminar la segunda linea: monto = 3 x precio1 (' || VARO_MONTO || ')', VARO_MONTO = 3 * VARPRECIO1);
    BEGIN
        pkg_detalle_pedido.sp_eliminar_detalle(-1);
        fallo_esperado('eliminar linea inexistente', -20002, 0);
    EXCEPTION WHEN OTHERS THEN fallo_esperado('eliminar linea inexistente', -20002, SQLCODE);
    END;

    DBMS_OUTPUT.PUT_LINE('=== 5. FLUJO DE ESTADOS Y FACTURA ===');
    BEGIN
        pkg_pedido.sp_cambiar_estado_pedido(VARP1, VARE_ENV, VARFACT_X);
        fallo_esperado('Pendiente -> Enviado (salta pasos)', -20006, 0);
    EXCEPTION WHEN OTHERS THEN fallo_esperado('Pendiente -> Enviado (salta pasos)', -20006, SQLCODE);
    END;
    BEGIN
        pkg_pedido.sp_cambiar_estado_pedido(-1, VARE_PAGADO, VARFACT_X);
        fallo_esperado('cambiar estado de un pedido inexistente', -20002, 0);
    EXCEPTION WHEN OTHERS THEN fallo_esperado('cambiar estado de un pedido inexistente', -20002, SQLCODE);
    END;
    BEGIN
        pkg_pedido.sp_cambiar_estado_pedido(VARP1, -1, VARFACT_X);
        fallo_esperado('cambiar a un estado inexistente', -20002, 0);
    EXCEPTION WHEN OTHERS THEN fallo_esperado('cambiar a un estado inexistente', -20002, SQLCODE);
    END;
    BEGIN
        pkg_pedido.sp_cambiar_estado_pedido(NULL, VARE_PAGADO, VARFACT_X);
        fallo_esperado('cambiar estado sin pedido', -20005, 0);
    EXCEPTION WHEN OTHERS THEN fallo_esperado('cambiar estado sin pedido', -20005, SQLCODE);
    END;
    pkg_pedido.sp_cambiar_estado_pedido(VARP1, VARE_PAGADO, VARFACT);
    leer_pedido(VARP1);
    verificar('Pendiente -> Pagado', VARO_NOMEST = 'Pagado');
    verificar('al pagar se genera la factura', VARFACT IS NOT NULL);
    SELECT subtotal, monto_total INTO VARSUBTOTAL, VARMONTOFAC FROM factura WHERE id_factura = VARFACT;
    verificar('factura: subtotal = monto del pedido y total = subtotal + 13%',
              VARSUBTOTAL = VARO_MONTO AND VARMONTOFAC = VARSUBTOTAL + ROUND(VARSUBTOTAL * 0.13, 2));
    BEGIN
        pkg_detalle_pedido.sp_agregar_detalle(VARP1, 1, 1, 1, 1, NULL, VARCONT);
        fallo_esperado('agregar linea a un pedido Pagado', -20006, 0);
    EXCEPTION WHEN OTHERS THEN fallo_esperado('agregar linea a un pedido Pagado', -20006, SQLCODE);
    END;
    BEGIN
        pkg_detalle_pedido.sp_actualizar_detalle(VARL1, 5, NULL);
        fallo_esperado('actualizar linea de un pedido Pagado', -20006, 0);
    EXCEPTION WHEN OTHERS THEN fallo_esperado('actualizar linea de un pedido Pagado', -20006, SQLCODE);
    END;
    BEGIN
        pkg_detalle_pedido.sp_eliminar_detalle(VARL1);
        fallo_esperado('eliminar linea de un pedido Pagado', -20006, 0);
    EXCEPTION WHEN OTHERS THEN fallo_esperado('eliminar linea de un pedido Pagado', -20006, SQLCODE);
    END;
    BEGIN
        pkg_pedido.sp_eliminar_pedido(VARP1);
        fallo_esperado('eliminar un pedido Pagado', -20006, 0);
    EXCEPTION WHEN OTHERS THEN fallo_esperado('eliminar un pedido Pagado', -20006, SQLCODE);
    END;
    BEGIN
        pkg_pedido.sp_cancelar_pedido(VARP1, VARU2);
        fallo_esperado('cancelar el pedido de otro usuario', -20006, 0);
    EXCEPTION WHEN OTHERS THEN fallo_esperado('cancelar el pedido de otro usuario', -20006, SQLCODE);
    END;
    BEGIN
        pkg_pedido.sp_cambiar_estado_pedido(VARP1, VARE_ENT, VARFACT_X);
        fallo_esperado('Pagado -> Entregado (salta pasos)', -20006, 0);
    EXCEPTION WHEN OTHERS THEN fallo_esperado('Pagado -> Entregado (salta pasos)', -20006, SQLCODE);
    END;
    pkg_pedido.sp_cambiar_estado_pedido(VARP1, VARE_PREP, VARFACT_X);
    leer_pedido(VARP1);
    verificar('Pagado -> En preparacion (sin factura nueva)', VARO_NOMEST = 'En preparacion' AND VARFACT_X IS NULL);
    pkg_pedido.sp_cambiar_estado_pedido(VARP1, VARE_ENV, VARFACT_X);
    pkg_pedido.sp_cambiar_estado_pedido(VARP1, VARE_ENT, VARFACT_X);
    leer_pedido(VARP1);
    verificar('En preparacion -> Enviado -> Entregado', VARO_NOMEST = 'Entregado');
    BEGIN
        pkg_pedido.sp_cambiar_estado_pedido(VARP1, VARE_CANC, VARFACT_X);
        fallo_esperado('Entregado -> Cancelado', -20006, 0);
    EXCEPTION WHEN OTHERS THEN fallo_esperado('Entregado -> Cancelado', -20006, SQLCODE);
    END;
    BEGIN
        pkg_pedido.sp_cancelar_pedido(VARP1, VARU1);
        fallo_esperado('el cliente cancela un pedido ya Entregado', -20006, 0);
    EXCEPTION WHEN OTHERS THEN fallo_esperado('el cliente cancela un pedido ya Entregado', -20006, SQLCODE);
    END;

    DBMS_OUTPUT.PUT_LINE('=== 6. CANCELAR Y ELIMINAR PEDIDOS ===');
    pkg_pedido.sp_insertar_pedido(VARU1, VARDIR1, VARP2);
    pkg_detalle_pedido.sp_agregar_detalle(VARP2, 1, 1, 1, 1, 'ZZ_PRUEBA pedido 2', VARL2);
    BEGIN
        pkg_pedido.sp_cancelar_pedido(VARP2, VARU2);
        fallo_esperado('cancelar pedido ajeno', -20006, 0);
    EXCEPTION WHEN OTHERS THEN fallo_esperado('cancelar pedido ajeno', -20006, SQLCODE);
    END;
    pkg_pedido.sp_cancelar_pedido(VARP2, VARU1);
    leer_pedido(VARP2);
    verificar('el cliente cancela su pedido Pendiente', VARO_NOMEST = 'Cancelado');
    BEGIN
        pkg_pedido.sp_cancelar_pedido(VARP2, VARU1);
        fallo_esperado('cancelar dos veces', -20006, 0);
    EXCEPTION WHEN OTHERS THEN fallo_esperado('cancelar dos veces', -20006, SQLCODE);
    END;
    BEGIN
        pkg_pedido.sp_cancelar_pedido(-1, VARU1);
        fallo_esperado('cancelar pedido inexistente', -20002, 0);
    EXCEPTION WHEN OTHERS THEN fallo_esperado('cancelar pedido inexistente', -20002, SQLCODE);
    END;
    pkg_pedido.sp_eliminar_pedido(VARP2);
    SELECT COUNT(*) INTO VARCONT FROM pedido WHERE id_pedido = VARP2;
    SELECT COUNT(*) INTO VARCONT2 FROM detalle_pedido WHERE id_pedido = VARP2;
    verificar('eliminar pedido Cancelado borra el pedido y sus lineas', VARCONT = 0 AND VARCONT2 = 0);
    BEGIN
        pkg_pedido.sp_eliminar_pedido(VARP2);
        fallo_esperado('eliminar pedido que ya no existe', -20002, 0);
    EXCEPTION WHEN OTHERS THEN fallo_esperado('eliminar pedido que ya no existe', -20002, SQLCODE);
    END;

    pkg_pedido.sp_insertar_pedido(VARU1, VARDIR1, VARP3);
    pkg_detalle_pedido.sp_agregar_detalle(VARP3, 1, 1, 1, 1, 'ZZ_PRUEBA pedido 3', VARL2);
    pkg_pedido.sp_eliminar_pedido(VARP3);
    SELECT COUNT(*) INTO VARCONT FROM pedido WHERE id_pedido = VARP3;
    verificar('eliminar un pedido Pendiente con lineas', VARCONT = 0);

    pkg_pedido.sp_insertar_pedido(VARU1, VARDIR1, VARP4);
    pkg_detalle_pedido.sp_agregar_detalle(VARP4, 1, 1, 1, 1, 'ZZ_PRUEBA pedido 4', VARL2);
    pkg_pedido.sp_cambiar_estado_pedido(VARP4, VARE_PAGADO, VARFACT4);
    pkg_pedido.sp_cambiar_estado_pedido(VARP4, VARE_CANC, VARFACT_X);
    leer_pedido(VARP4);
    verificar('Pagado -> Cancelado', VARO_NOMEST = 'Cancelado');
    BEGIN
        pkg_pedido.sp_eliminar_pedido(VARP4);
        fallo_esperado('eliminar pedido Cancelado que ya tiene factura', -20003, 0);
    EXCEPTION WHEN OTHERS THEN fallo_esperado('eliminar pedido Cancelado que ya tiene factura', -20003, SQLCODE);
    END;

    DBMS_OUTPUT.PUT_LINE('=== 7. REPORTES CON CURSOR ===');
    pkg_reportes_compra.sp_reporte_pedidos_por_estado(VARCURSOR);
    VARCONT := 0;
    VARENCONTRADO := FALSE;
    LOOP
        FETCH VARCURSOR INTO VARR_ID, VARR_NOM, VARR_NUM1, VARR_NUM2;
        EXIT WHEN VARCURSOR%NOTFOUND;
        VARCONT := VARCONT + 1;
        DBMS_OUTPUT.PUT_LINE('   -> ' || VARR_ID || ' | ' || VARR_NOM || ' | pedidos: ' || VARR_NUM1 || ' | monto: ' || VARR_NUM2);
        IF VARR_NOM = 'Entregado' AND VARR_NUM1 >= 1 AND VARR_NUM2 >= 3 * VARPRECIO1 THEN
            VARENCONTRADO := TRUE;
        END IF;
    END LOOP;
    CLOSE VARCURSOR;
    SELECT COUNT(*) INTO VARCONT2 FROM estado_pedido;
    verificar('reporte por estado devuelve una fila por estado', VARCONT = VARCONT2);
    verificar('el reporte cuenta el pedido Entregado de la prueba', VARENCONTRADO);

    pkg_reportes_compra.sp_reporte_productos_vendidos(VARCURSOR);
    VARENCONTRADO := FALSE;
    LOOP
        FETCH VARCURSOR INTO VARR_ID, VARR_NOM, VARR_NUM1, VARR_NUM2;
        EXIT WHEN VARCURSOR%NOTFOUND;
        DBMS_OUTPUT.PUT_LINE('   -> ' || VARR_ID || ' | ' || VARR_NOM || ' | unidades: ' || VARR_NUM1 || ' | ingresos: ' || VARR_NUM2);
        IF VARR_ID = 1 AND VARR_NUM1 >= 3 THEN
            VARENCONTRADO := TRUE;
        END IF;
    END LOOP;
    CLOSE VARCURSOR;
    verificar('productos vendidos incluye el Cuadro grabado con 3 o mas unidades', VARENCONTRADO);

    DBMS_OUTPUT.PUT_LINE('=== 8. VISTAS ===');
    SELECT COUNT(*) INTO VARCONT FROM v_pedidos_resumen WHERE id_pedido = VARP1 AND cantidad_lineas = 1 AND nombre_estado = 'Entregado';
    verificar('v_pedidos_resumen muestra el pedido con 1 linea y su estado', VARCONT = 1);
    SELECT COUNT(*) INTO VARCONT FROM v_detalle_pedido_completo WHERE id_pedido = VARP1 AND subtotal_linea = 3 * VARPRECIO1;
    verificar('v_detalle_pedido_completo muestra el subtotal de la linea', VARCONT = 1);

    DBMS_OUTPUT.PUT_LINE('=== 9. LIMPIEZA ===');
    -- Limpieza directa: los pedidos Pagado, Entregado o con factura no se borran con procedimientos
    DELETE FROM factura WHERE id_pedido IN (VARP1, VARP4);
    DELETE FROM detalle_pedido WHERE id_pedido IN (VARP1, VARP4);
    EXECUTE IMMEDIATE 'ALTER TRIGGER trg_pedido_bd DISABLE';   -- P1 y P4 quedan Entregado: se apaga el trigger solo para limpiar
    DELETE FROM pedido WHERE id_pedido IN (VARP1, VARP4);
    EXECUTE IMMEDIATE 'ALTER TRIGGER trg_pedido_bd ENABLE';   -- se vuelve a encender
    COMMIT;
    pkg_direccion_envio.sp_direccion_eliminar(VARDIR1);
    pkg_direccion_envio.sp_direccion_eliminar(VARDIR2);
    DBMS_OUTPUT.PUT_LINE('   datos de prueba eliminados');

    DBMS_OUTPUT.PUT_LINE('==============================');
    IF VARFALLOS = 0 THEN
        DBMS_OUTPUT.PUT_LINE('PRUEBAS COMPLETADAS SIN FALLOS');
    ELSE
        DBMS_OUTPUT.PUT_LINE('PRUEBAS CON FALLOS: ' || VARFALLOS);
    END IF;
END;
/

-- Vistas (no deben dar error)
SELECT * FROM v_pedidos_resumen ORDER BY id_pedido;
SELECT * FROM v_detalle_pedido_completo ORDER BY id_detalle;

-- Verificacion final: todas las filas deben ser 0 (no queda nada de la prueba)
SELECT 'direccion_envio' AS tabla, COUNT(*) AS restantes FROM direccion_envio WHERE senas_exactas LIKE 'ZZ_PRUEBA%'
UNION ALL
SELECT 'detalle_pedido', COUNT(*) FROM detalle_pedido WHERE texto_personalizado LIKE 'ZZ_PRUEBA%'
UNION ALL
SELECT 'estado_pedido', COUNT(*) FROM estado_pedido WHERE nombre_estado LIKE 'ZZ_PRUEBA%';
