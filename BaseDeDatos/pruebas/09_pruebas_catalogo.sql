SET SERVEROUTPUT ON;

-- Sesion sin DML paralelo (evita ORA-12860 en la conexion _high); el ROLLBACK evita ORA-12841
ROLLBACK;
ALTER SESSION DISABLE PARALLEL DML;

-- Limpieza previa (por si una corrida anterior se interrumpio a la mitad)
DELETE FROM producto_material WHERE id_producto IN (SELECT id_producto FROM producto WHERE nombre_producto LIKE 'ZZ_PRUEBA%');
DELETE FROM producto_tamano   WHERE id_producto IN (SELECT id_producto FROM producto WHERE nombre_producto LIKE 'ZZ_PRUEBA%');
DELETE FROM producto  WHERE nombre_producto    LIKE 'ZZ_PRUEBA%';
DELETE FROM categoria WHERE nombre_categoria   LIKE 'ZZ_PRUEBA%';
DELETE FROM tamano    WHERE descripcion_tamano LIKE 'ZZ_PRUEBA%';
DELETE FROM material  WHERE nombre_material    LIKE 'ZZ_PRUEBA%';
COMMIT;

DECLARE
    VARID_CAT     NUMBER;
    VARID_TAM1    NUMBER;
    VARID_TAM2    NUMBER;
    VARID_MAT1    NUMBER;
    VARID_MAT2    NUMBER;
    VARID_PRO     NUMBER;
    VARID_PT1     NUMBER;
    VARID_PT2     NUMBER;
    VARID_X       NUMBER;
    VARIDCAT_OUT  NUMBER;
    VARNOMBRE     VARCHAR2(200);
    VARDESC       VARCHAR2(4000);
    VARNOMCAT     VARCHAR2(200);
    VARPRECIO     NUMBER;
    VARIMG        VARCHAR2(500);
    VARCURSOR     SYS_REFCURSOR;
    VARCONTADOR   NUMBER;
    VARFALLOS     NUMBER := 0;

    -- variables para leer cursores
    VARC_ID       NUMBER;
    VARC_TXT      VARCHAR2(4000);
    VARC_TXT2     VARCHAR2(4000);
    VARC_NUM1     NUMBER;
    VARC_NUM2     NUMBER;
    VARP_ID       NUMBER;
    VARP_NOM      VARCHAR2(200);
    VARP_DESC     VARCHAR2(4000);
    VARP_PRECIO   NUMBER;
    VARP_IMG      VARCHAR2(500);
    VARP_IDCAT    NUMBER;
    VARP_NOMCAT   VARCHAR2(200);
    VARV_ID_PRO   NUMBER;
    VARV_NOM_PRO  VARCHAR2(200);
    VARV_NOM_CAT  VARCHAR2(200);
    VARV_ID_TAM   NUMBER;
    VARV_DES_TAM  VARCHAR2(200);
    VARV_ID_MAT   NUMBER;
    VARV_NOM_MAT  VARCHAR2(200);
    VARV_BASE     NUMBER;
    VARV_AJUSTE   NUMBER;
    VARV_FINAL    NUMBER;

    PROCEDURE verificar (p_prueba IN VARCHAR2, p_ok IN BOOLEAN) IS
    BEGIN
        IF p_ok THEN
            DBMS_OUTPUT.PUT_LINE('   [OK]    ' || p_prueba);
        ELSE
            VARFALLOS := VARFALLOS + 1;
            DBMS_OUTPUT.PUT_LINE('   [FALLO] ' || p_prueba);
        END IF;
    END;
BEGIN
    DBMS_OUTPUT.PUT_LINE('=== 1. CATEGORIA ===');
    pkg_categoria.sp_insertar_categoria('ZZ_PRUEBA Categoria', 'Descripcion de prueba', VARID_CAT);
    verificar('insertar categoria devuelve id', VARID_CAT IS NOT NULL);

    pkg_categoria.sp_obtener_categoria(VARID_CAT, VARNOMBRE, VARDESC);
    verificar('obtener categoria: ' || VARNOMBRE, VARNOMBRE = 'ZZ_PRUEBA Categoria');

    pkg_categoria.sp_actualizar_categoria(VARID_CAT, 'ZZ_PRUEBA Categoria Editada', 'Descripcion editada');
    pkg_categoria.sp_obtener_categoria(VARID_CAT, VARNOMBRE, VARDESC);
    verificar('actualizar categoria: ' || VARNOMBRE, VARNOMBRE = 'ZZ_PRUEBA Categoria Editada' AND VARDESC = 'Descripcion editada');

    pkg_categoria.sp_obtener_categoria(-1, VARNOMBRE, VARDESC);
    verificar('obtener categoria inexistente devuelve N/A', VARNOMBRE = 'N/A');

    pkg_categoria.sp_listar_categorias(VARCURSOR);
    VARCONTADOR := 0;
    LOOP
        FETCH VARCURSOR INTO VARC_ID, VARC_TXT, VARC_TXT2;
        EXIT WHEN VARCURSOR%NOTFOUND;
        VARCONTADOR := VARCONTADOR + 1;
    END LOOP;
    CLOSE VARCURSOR;
    DBMS_OUTPUT.PUT_LINE('   categorias listadas: ' || VARCONTADOR);
    verificar('listar categorias (semilla 3 + prueba 1)', VARCONTADOR >= 4);

    BEGIN
        pkg_categoria.sp_insertar_categoria('ZZ_PRUEBA Categoria Editada', NULL, VARID_X);
        verificar('categoria duplicada debe fallar', FALSE);
    EXCEPTION
        WHEN OTHERS THEN
            verificar('categoria duplicada -> ORA-20001', SQLCODE = -20001);
    END;

    BEGIN
        pkg_categoria.sp_insertar_categoria('   ', NULL, VARID_X);
        verificar('categoria sin nombre debe fallar', FALSE);
    EXCEPTION
        WHEN OTHERS THEN
            verificar('categoria sin nombre -> ORA-20005', SQLCODE = -20005);
    END;

    BEGIN
        pkg_categoria.sp_actualizar_categoria(-1, 'ZZ_PRUEBA Inexistente', NULL);
        verificar('actualizar categoria inexistente debe fallar', FALSE);
    EXCEPTION
        WHEN OTHERS THEN
            verificar('actualizar categoria inexistente -> ORA-20002', SQLCODE = -20002);
    END;

    DBMS_OUTPUT.PUT_LINE('=== 2. TAMANO ===');
    pkg_tamano.sp_insertar_tamano('ZZ_PRUEBA Tam A', VARID_TAM1);
    pkg_tamano.sp_insertar_tamano('ZZ_PRUEBA Tam B', VARID_TAM2);
    verificar('insertar dos tamanos', VARID_TAM1 IS NOT NULL AND VARID_TAM2 IS NOT NULL AND VARID_TAM1 <> VARID_TAM2);

    pkg_tamano.sp_obtener_tamano(VARID_TAM1, VARNOMBRE);
    verificar('obtener tamano: ' || VARNOMBRE, VARNOMBRE = 'ZZ_PRUEBA Tam A');

    pkg_tamano.sp_actualizar_tamano(VARID_TAM1, 'ZZ_PRUEBA Tam A editado');
    pkg_tamano.sp_obtener_tamano(VARID_TAM1, VARNOMBRE);
    verificar('actualizar tamano: ' || VARNOMBRE, VARNOMBRE = 'ZZ_PRUEBA Tam A editado');

    pkg_tamano.sp_obtener_tamano(-1, VARNOMBRE);
    verificar('obtener tamano inexistente devuelve N/A', VARNOMBRE = 'N/A');

    pkg_tamano.sp_listar_tamanos(VARCURSOR);
    VARCONTADOR := 0;
    LOOP
        FETCH VARCURSOR INTO VARC_ID, VARC_TXT;
        EXIT WHEN VARCURSOR%NOTFOUND;
        VARCONTADOR := VARCONTADOR + 1;
    END LOOP;
    CLOSE VARCURSOR;
    DBMS_OUTPUT.PUT_LINE('   tamanos listados: ' || VARCONTADOR);
    verificar('listar tamanos (semilla 3 + prueba 2)', VARCONTADOR >= 5);

    BEGIN
        pkg_tamano.sp_actualizar_tamano(VARID_TAM2, 'ZZ_PRUEBA Tam A editado');
        verificar('tamano duplicado debe fallar', FALSE);
    EXCEPTION
        WHEN OTHERS THEN
            verificar('tamano duplicado -> ORA-20001', SQLCODE = -20001);
    END;

    BEGIN
        pkg_tamano.sp_actualizar_tamano(-1, 'ZZ_PRUEBA Inexistente');
        verificar('actualizar tamano inexistente debe fallar', FALSE);
    EXCEPTION
        WHEN OTHERS THEN
            verificar('actualizar tamano inexistente -> ORA-20002', SQLCODE = -20002);
    END;

    DBMS_OUTPUT.PUT_LINE('=== 3. MATERIAL ===');
    pkg_material.sp_insertar_material('ZZ_PRUEBA Mat A', VARID_MAT1);
    pkg_material.sp_insertar_material('ZZ_PRUEBA Mat B', VARID_MAT2);
    verificar('insertar dos materiales', VARID_MAT1 IS NOT NULL AND VARID_MAT2 IS NOT NULL AND VARID_MAT1 <> VARID_MAT2);

    pkg_material.sp_obtener_material(VARID_MAT1, VARNOMBRE);
    verificar('obtener material: ' || VARNOMBRE, VARNOMBRE = 'ZZ_PRUEBA Mat A');

    pkg_material.sp_actualizar_material(VARID_MAT1, 'ZZ_PRUEBA Mat A editado');
    pkg_material.sp_obtener_material(VARID_MAT1, VARNOMBRE);
    verificar('actualizar material: ' || VARNOMBRE, VARNOMBRE = 'ZZ_PRUEBA Mat A editado');

    pkg_material.sp_obtener_material(-1, VARNOMBRE);
    verificar('obtener material inexistente devuelve N/A', VARNOMBRE = 'N/A');

    pkg_material.sp_listar_materiales(VARCURSOR);
    VARCONTADOR := 0;
    LOOP
        FETCH VARCURSOR INTO VARC_ID, VARC_TXT;
        EXIT WHEN VARCURSOR%NOTFOUND;
        VARCONTADOR := VARCONTADOR + 1;
    END LOOP;
    CLOSE VARCURSOR;
    DBMS_OUTPUT.PUT_LINE('   materiales listados: ' || VARCONTADOR);
    verificar('listar materiales (semilla 4 + prueba 2)', VARCONTADOR >= 6);

    BEGIN
        pkg_material.sp_actualizar_material(VARID_MAT2, 'ZZ_PRUEBA Mat A editado');
        verificar('material duplicado debe fallar', FALSE);
    EXCEPTION
        WHEN OTHERS THEN
            verificar('material duplicado -> ORA-20001', SQLCODE = -20001);
    END;

    DBMS_OUTPUT.PUT_LINE('=== 4. PRODUCTO ===');
    pkg_producto.sp_insertar_producto(VARID_CAT, 'ZZ_PRUEBA Producto', 'Descripcion del producto', 10000, 'http://img.test/p.png', VARID_PRO);
    verificar('insertar producto devuelve id', VARID_PRO IS NOT NULL);

    pkg_producto.sp_obtener_producto(VARID_PRO, VARIDCAT_OUT, VARNOMBRE, VARDESC, VARPRECIO, VARIMG, VARNOMCAT);
    verificar('obtener producto: ' || VARNOMBRE || ' / ' || VARNOMCAT || ' / ' || VARPRECIO,
              VARNOMBRE = 'ZZ_PRUEBA Producto' AND VARPRECIO = 10000 AND VARIDCAT_OUT = VARID_CAT
              AND VARNOMCAT = 'ZZ_PRUEBA Categoria Editada');

    pkg_producto.sp_actualizar_producto(VARID_PRO, VARID_CAT, 'ZZ_PRUEBA Producto', 'Descripcion editada', 11000, 'http://img.test/p2.png');
    pkg_producto.sp_obtener_producto(VARID_PRO, VARIDCAT_OUT, VARNOMBRE, VARDESC, VARPRECIO, VARIMG, VARNOMCAT);
    verificar('actualizar producto: precio ' || VARPRECIO, VARPRECIO = 11000 AND VARDESC = 'Descripcion editada');

    pkg_producto.sp_obtener_producto(-1, VARIDCAT_OUT, VARNOMBRE, VARDESC, VARPRECIO, VARIMG, VARNOMCAT);
    verificar('obtener producto inexistente devuelve N/A', VARNOMBRE = 'N/A' AND VARPRECIO IS NULL);

    pkg_producto.sp_listar_productos(VARCURSOR);
    VARCONTADOR := 0;
    LOOP
        FETCH VARCURSOR INTO VARP_ID, VARP_NOM, VARP_DESC, VARP_PRECIO, VARP_IMG, VARP_IDCAT, VARP_NOMCAT;
        EXIT WHEN VARCURSOR%NOTFOUND;
        VARCONTADOR := VARCONTADOR + 1;
    END LOOP;
    CLOSE VARCURSOR;
    DBMS_OUTPUT.PUT_LINE('   productos listados: ' || VARCONTADOR);
    verificar('listar productos (semilla 6 + prueba 1)', VARCONTADOR >= 7);

    pkg_producto.sp_listar_productos_categoria(VARID_CAT, VARCURSOR);
    VARCONTADOR := 0;
    LOOP
        FETCH VARCURSOR INTO VARP_ID, VARP_NOM, VARP_DESC, VARP_PRECIO, VARP_IMG, VARP_IDCAT, VARP_NOMCAT;
        EXIT WHEN VARCURSOR%NOTFOUND;
        VARCONTADOR := VARCONTADOR + 1;
    END LOOP;
    CLOSE VARCURSOR;
    verificar('listar productos de la categoria de prueba = 1', VARCONTADOR = 1);

    BEGIN
        pkg_producto.sp_insertar_producto(-999, 'ZZ_PRUEBA Huerfano', NULL, 100, NULL, VARID_X);
        verificar('producto con categoria inexistente debe fallar', FALSE);
    EXCEPTION
        WHEN OTHERS THEN
            verificar('producto con categoria inexistente -> ORA-20004', SQLCODE = -20004);
    END;

    BEGIN
        pkg_producto.sp_insertar_producto(VARID_CAT, 'ZZ_PRUEBA Sin precio', NULL, NULL, NULL, VARID_X);
        verificar('producto sin precio debe fallar', FALSE);
    EXCEPTION
        WHEN OTHERS THEN
            verificar('producto sin precio -> ORA-20005', SQLCODE = -20005);
    END;

    DBMS_OUTPUT.PUT_LINE('=== 5. VARIANTES (producto_tamano / producto_material) ===');
    pkg_producto_tamano.sp_asignar_producto_tamano(VARID_PRO, VARID_TAM1, 0, VARID_PT1);
    pkg_producto_tamano.sp_asignar_producto_tamano(VARID_PRO, VARID_TAM2, 2500, VARID_PT2);
    pkg_producto_material.sp_asignar_producto_material(VARID_PRO, VARID_MAT1);
    pkg_producto_material.sp_asignar_producto_material(VARID_PRO, VARID_MAT2);
    verificar('asignar 2 tamanos y 2 materiales', VARID_PT1 IS NOT NULL AND VARID_PT2 IS NOT NULL);

    BEGIN
        pkg_producto_tamano.sp_asignar_producto_tamano(VARID_PRO, VARID_TAM1, 0, VARID_X);
        verificar('tamano repetido en el producto debe fallar', FALSE);
    EXCEPTION
        WHEN OTHERS THEN
            verificar('tamano repetido en el producto -> ORA-20001', SQLCODE = -20001);
    END;

    BEGIN
        pkg_producto_material.sp_asignar_producto_material(VARID_PRO, VARID_MAT1);
        verificar('material repetido en el producto debe fallar', FALSE);
    EXCEPTION
        WHEN OTHERS THEN
            verificar('material repetido en el producto -> ORA-20001', SQLCODE = -20001);
    END;

    pkg_producto_tamano.sp_listar_producto_tamanos(VARID_PRO, VARCURSOR);
    VARCONTADOR := 0;
    LOOP
        FETCH VARCURSOR INTO VARC_ID, VARC_NUM1, VARC_TXT, VARC_NUM2;
        EXIT WHEN VARCURSOR%NOTFOUND;
        VARCONTADOR := VARCONTADOR + 1;
        DBMS_OUTPUT.PUT_LINE('   tamano ' || VARC_NUM1 || ' | ' || VARC_TXT || ' | ajuste ' || VARC_NUM2);
    END LOOP;
    CLOSE VARCURSOR;
    verificar('listar tamanos del producto = 2', VARCONTADOR = 2);

    pkg_producto_material.sp_listar_producto_materiales(VARID_PRO, VARCURSOR);
    VARCONTADOR := 0;
    LOOP
        FETCH VARCURSOR INTO VARC_ID, VARC_TXT;
        EXIT WHEN VARCURSOR%NOTFOUND;
        VARCONTADOR := VARCONTADOR + 1;
        DBMS_OUTPUT.PUT_LINE('   material ' || VARC_ID || ' | ' || VARC_TXT);
    END LOOP;
    CLOSE VARCURSOR;
    verificar('listar materiales del producto = 2', VARCONTADOR = 2);

    pkg_producto_tamano.sp_listar_variantes(VARID_PRO, VARCURSOR);
    VARCONTADOR := 0;
    LOOP
        FETCH VARCURSOR INTO VARV_ID_PRO, VARV_NOM_PRO, VARV_NOM_CAT, VARV_ID_TAM, VARV_DES_TAM,
                             VARV_ID_MAT, VARV_NOM_MAT, VARV_BASE, VARV_AJUSTE, VARV_FINAL;
        EXIT WHEN VARCURSOR%NOTFOUND;
        VARCONTADOR := VARCONTADOR + 1;
        DBMS_OUTPUT.PUT_LINE('   variante ' || VARV_DES_TAM || ' + ' || VARV_NOM_MAT || ' = ' || VARV_FINAL);
    END LOOP;
    CLOSE VARCURSOR;
    verificar('listar variantes = 2 tamanos x 2 materiales = 4', VARCONTADOR = 4);

    DBMS_OUTPUT.PUT_LINE('=== 6. FUNCIONES ===');
    verificar('fn_precio_final 11000 + 2500 = 13500', pkg_funciones_catalogo.fn_precio_final(VARID_PRO, VARID_TAM2) = 13500);
    verificar('fn_precio_final con ajuste 0 = 11000', pkg_funciones_catalogo.fn_precio_final(VARID_PRO, VARID_TAM1) = 11000);
    verificar('fn_precio_final de tamano no asignado es NULL', pkg_funciones_catalogo.fn_precio_final(VARID_PRO, -1) IS NULL);
    verificar('fn_existe_variante valida = 1', pkg_funciones_catalogo.fn_existe_variante(VARID_PRO, VARID_TAM1, VARID_MAT1) = 1);
    verificar('fn_existe_variante con material no permitido = 0', pkg_funciones_catalogo.fn_existe_variante(VARID_PRO, VARID_TAM1, -1) = 0);
    verificar('fn_existe_variante con tamano no permitido = 0', pkg_funciones_catalogo.fn_existe_variante(VARID_PRO, -1, VARID_MAT1) = 0);
    verificar('fn_contar_productos_categoria = 1', pkg_funciones_catalogo.fn_contar_productos_categoria(VARID_CAT) = 1);

    pkg_producto_tamano.sp_actualizar_producto_tamano(VARID_PT2, 3000);
    verificar('actualizar ajuste: 11000 + 3000 = 14000', pkg_funciones_catalogo.fn_precio_final(VARID_PRO, VARID_TAM2) = 14000);

    BEGIN
        pkg_producto_tamano.sp_actualizar_producto_tamano(-1, 100);
        verificar('actualizar asignacion inexistente debe fallar', FALSE);
    EXCEPTION
        WHEN OTHERS THEN
            verificar('actualizar asignacion inexistente -> ORA-20002', SQLCODE = -20002);
    END;

    DBMS_OUTPUT.PUT_LINE('=== 7. REPORTE CON CURSOR EXPLICITO ===');
    pkg_reportes_catalogo.sp_reporte_catalogo_interno(VARCURSOR);
    VARCONTADOR := 0;
    LOOP
        FETCH VARCURSOR INTO VARC_ID, VARC_TXT, VARC_NUM1, VARC_NUM2;
        EXIT WHEN VARCURSOR%NOTFOUND;
        VARCONTADOR := VARCONTADOR + 1;
        DBMS_OUTPUT.PUT_LINE('   -> ' || VARC_ID || ' | ' || VARC_TXT || ' | productos: ' || VARC_NUM1 || ' | promedio base: ' || VARC_NUM2);
    END LOOP;
    CLOSE VARCURSOR;
    verificar('reporte devuelve una fila por categoria', VARCONTADOR >= 4);

    DBMS_OUTPUT.PUT_LINE('=== 8. ELIMINAR CON REGISTROS DEPENDIENTES (debe fallar) ===');
    BEGIN
        pkg_categoria.sp_eliminar_categoria(VARID_CAT);
        verificar('eliminar categoria con productos debe fallar', FALSE);
    EXCEPTION
        WHEN OTHERS THEN
            verificar('eliminar categoria con productos -> ORA-20003', SQLCODE = -20003);
    END;

    BEGIN
        pkg_tamano.sp_eliminar_tamano(VARID_TAM1);
        verificar('eliminar tamano asignado debe fallar', FALSE);
    EXCEPTION
        WHEN OTHERS THEN
            verificar('eliminar tamano asignado -> ORA-20003', SQLCODE = -20003);
    END;

    BEGIN
        pkg_material.sp_eliminar_material(VARID_MAT1);
        verificar('eliminar material asignado debe fallar', FALSE);
    EXCEPTION
        WHEN OTHERS THEN
            verificar('eliminar material asignado -> ORA-20003', SQLCODE = -20003);
    END;

    BEGIN
        pkg_producto.sp_eliminar_producto(-1);
        verificar('eliminar producto inexistente debe fallar', FALSE);
    EXCEPTION
        WHEN OTHERS THEN
            verificar('eliminar producto inexistente -> ORA-20002', SQLCODE = -20002);
    END;

    DBMS_OUTPUT.PUT_LINE('=== 9. LIMPIEZA CON PROCEDIMIENTOS ===');
    pkg_producto_tamano.sp_eliminar_producto_tamano(VARID_PT2);
    verificar('tamano quitado del producto: la variante ya no es valida', pkg_funciones_catalogo.fn_existe_variante(VARID_PRO, VARID_TAM2, VARID_MAT1) = 0);

    BEGIN
        pkg_producto_tamano.sp_eliminar_producto_tamano(VARID_PT2);
        verificar('quitar dos veces el mismo tamano debe fallar', FALSE);
    EXCEPTION
        WHEN OTHERS THEN
            verificar('quitar dos veces el mismo tamano -> ORA-20002', SQLCODE = -20002);
    END;

    pkg_producto_tamano.sp_eliminar_producto_tamano(VARID_PT1);
    pkg_producto_material.sp_eliminar_producto_material(VARID_PRO, VARID_MAT1);
    pkg_producto_material.sp_eliminar_producto_material(VARID_PRO, VARID_MAT2);
    pkg_producto.sp_eliminar_producto(VARID_PRO);
    pkg_tamano.sp_eliminar_tamano(VARID_TAM1);
    pkg_tamano.sp_eliminar_tamano(VARID_TAM2);
    pkg_material.sp_eliminar_material(VARID_MAT1);
    pkg_material.sp_eliminar_material(VARID_MAT2);
    pkg_categoria.sp_eliminar_categoria(VARID_CAT);
    DBMS_OUTPUT.PUT_LINE('   datos de prueba eliminados');

    DBMS_OUTPUT.PUT_LINE('==============================');
    IF VARFALLOS = 0 THEN
        DBMS_OUTPUT.PUT_LINE('PRUEBAS COMPLETADAS SIN FALLOS');
    ELSE
        DBMS_OUTPUT.PUT_LINE('PRUEBAS CON FALLOS: ' || VARFALLOS);
    END IF;
END;
/

-- Vistas (no deben dar error y la de productos debe mostrar al menos los 6 de la semilla)
SELECT id_producto, nombre_producto, precio_base, nombre_categoria FROM v_productos_general ORDER BY id_producto;
SELECT id_producto, nombre_producto, descripcion_tamano, nombre_material, precio_final FROM v_variantes_producto ORDER BY id_producto, id_tamano, id_material;

-- Verificacion final: todas las filas deben ser 0 (no queda nada de la prueba)
SELECT 'categoria' AS tabla, COUNT(*) AS restantes FROM categoria WHERE nombre_categoria LIKE 'ZZ_PRUEBA%'
UNION ALL
SELECT 'producto', COUNT(*) FROM producto WHERE nombre_producto LIKE 'ZZ_PRUEBA%'
UNION ALL
SELECT 'tamano', COUNT(*) FROM tamano WHERE descripcion_tamano LIKE 'ZZ_PRUEBA%'
UNION ALL
SELECT 'material', COUNT(*) FROM material WHERE nombre_material LIKE 'ZZ_PRUEBA%';
