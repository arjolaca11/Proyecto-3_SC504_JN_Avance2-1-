SET SERVEROUTPUT ON;                                -- muestra lo que imprime DBMS_OUTPUT

-- Sesion sin DML paralelo (evita ORA-12860 en la conexion _high); el ROLLBACK evita ORA-12841
ROLLBACK;
ALTER SESSION DISABLE PARALLEL DML;

-- LIMPIEZA PREVIA: borra restos de una corrida anterior interrumpida
BEGIN
    DELETE FROM direccion_envio WHERE senas_exactas LIKE 'ZZ_REGEX%';       -- direcciones de prueba
    DELETE FROM mensaje_contacto WHERE asunto = 'ZZ_REGEX';                 -- mensajes de prueba
    DELETE FROM producto WHERE nombre_producto LIKE 'ZZ_REGEX%';            -- productos de prueba
    DELETE FROM usuario WHERE correo LIKE 'trigger.regex%';                 -- usuarios de prueba
    COMMIT;                                                                 -- confirma la limpieza
END;
/

DECLARE
    VARCURSOR   SYS_REFCURSOR;          -- cursor de sistema que devuelve cada procedimiento del paquete
    VARU1       NUMBER;                 -- usuario de prueba (dueno de la direccion)
    VARCAT      NUMBER;                 -- categoria existente para el producto de prueba
    VARDOMINIO  VARCHAR2(200);          -- dominio leido del cursor
    VARCANT     NUMBER;                 -- cantidad leida del cursor
    VARID       NUMBER;                 -- id leido del cursor
    VARNOMBRE   VARCHAR2(200);          -- nombre leido del cursor
    VARTEXTO1   VARCHAR2(2000);         -- texto leido del cursor (descripcion, provincia o correo)
    VARTEXTO2   VARCHAR2(2000);         -- texto leido del cursor (codigo postal o telefono)
    VARPRECIO   NUMBER;                 -- precio leido del cursor
    VARGMAIL    NUMBER := 0;            -- cantidad de usuarios gmail.com encontrada
    VARUCR      NUMBER := 0;            -- cantidad de usuarios ucr.ac.cr encontrada
    VARFILAS    NUMBER := 0;            -- cuenta las filas leidas de un cursor
    VARPOSTAL   BOOLEAN := FALSE;       -- indica si se encontro el codigo postal malo
    VARTELEF    BOOLEAN := FALSE;       -- indica si se encontro el telefono de prueba
    VARCODE     NUMBER := 0;            -- codigo de error capturado (0 = no hubo error)
    VARTEXTO    VARCHAR2(200);          -- resultado de limpiar_espacios
    VARFALLOS   NUMBER := 0;            -- cuenta cuantas verificaciones fallaron

    PROCEDURE verificar(p_desc VARCHAR2, p_ok BOOLEAN) IS          -- imprime [OK] o [FALLO]
    BEGIN
        IF p_ok THEN                                                -- si la condicion se cumple
            DBMS_OUTPUT.PUT_LINE('   [OK] ' || p_desc);             -- imprime OK
        ELSE                                                        -- si no se cumple
            DBMS_OUTPUT.PUT_LINE('   [FALLO] ' || p_desc);          -- imprime FALLO
            VARFALLOS := VARFALLOS + 1;                             -- suma un fallo
        END IF;
    END;
BEGIN
    -- ---------- Datos de prueba ----------
    SELECT MIN(id_categoria) INTO VARCAT FROM categoria;            -- usa cualquier categoria que ya exista
    INSERT INTO usuario (id_usuario, nombre, correo, contrasena) VALUES (seq_usuario.NEXTVAL, 'Regex Uno',  'trigger.regex1@gmail.com', 'x') RETURNING id_usuario INTO VARU1;   -- usuario gmail
    INSERT INTO usuario (id_usuario, nombre, correo, contrasena) VALUES (seq_usuario.NEXTVAL, 'Regex Dos',  'trigger.regex2@gmail.com', 'x');   -- otro usuario gmail
    INSERT INTO usuario (id_usuario, nombre, correo, contrasena) VALUES (seq_usuario.NEXTVAL, 'Regex Tres', 'trigger.regex3@ucr.ac.cr', 'x');   -- usuario de otro dominio
    INSERT INTO direccion_envio (id_direccion, id_usuario, provincia, canton, distrito, senas_exactas, codigo_postal)   -- direccion con codigo postal malo
        VALUES (seq_direccion_envio.NEXTVAL, VARU1, 'Heredia', 'Heredia', 'Heredia', 'ZZ_REGEX casa de prueba', '12AB');
    INSERT INTO mensaje_contacto (id_mensaje, nombre_remitente, correo_remitente, asunto, mensaje)   -- mensaje que trae un telefono
        VALUES (seq_mensaje_contacto.NEXTVAL, 'Regex', 'regex@ejemplo.com', 'ZZ_REGEX', 'Llameme al 8888-1234 por favor');
    INSERT INTO producto (id_producto, id_categoria, nombre_producto, descripcion, precio_base)   -- producto que cumple el patron de busqueda
        VALUES (seq_producto.NEXTVAL, VARCAT, 'ZZ_REGEX Cuadro de prueba', 'Producto temporal', 10);

    -- ---------- Consulta 1: correos_por_dominio ----------
    DBMS_OUTPUT.PUT_LINE('=== 1. pkg_consultas_regex.correos_por_dominio ===');
    pkg_consultas_regex.correos_por_dominio(VARCURSOR);             -- llama al procedimiento
    LOOP                                                            -- recorre el cursor fila por fila
        FETCH VARCURSOR INTO VARDOMINIO, VARCANT;                   -- lee dominio y cantidad
        EXIT WHEN VARCURSOR%NOTFOUND;                               -- sale cuando ya no hay filas
        DBMS_OUTPUT.PUT_LINE('   ' || VARDOMINIO || ' -> ' || VARCANT || ' usuario(s)');   -- imprime la fila
        IF VARDOMINIO = 'gmail.com' THEN VARGMAIL := VARCANT; END IF;       -- guarda el conteo de gmail
        IF VARDOMINIO = 'ucr.ac.cr' THEN VARUCR := VARCANT; END IF;         -- guarda el conteo de ucr
    END LOOP;
    CLOSE VARCURSOR;                                                -- cierra el cursor
    verificar('gmail.com tiene al menos 2 usuarios (' || VARGMAIL || ')', VARGMAIL >= 2);
    verificar('ucr.ac.cr tiene al menos 1 usuario (' || VARUCR || ')', VARUCR >= 1);

    -- ---------- Consulta 2: buscar_productos ----------
    DBMS_OUTPUT.PUT_LINE('=== 2. pkg_consultas_regex.buscar_productos ===');
    VARFILAS := 0;                                                  -- reinicia el contador
    pkg_consultas_regex.buscar_productos('^ZZ_REGEX (cuadro|copa)', VARCURSOR);   -- patron: empieza con ZZ_REGEX y luego cuadro o copa
    LOOP                                                            -- recorre el cursor fila por fila
        FETCH VARCURSOR INTO VARID, VARNOMBRE, VARTEXTO1, VARPRECIO;   -- lee los 4 campos
        EXIT WHEN VARCURSOR%NOTFOUND;                               -- sale cuando ya no hay filas
        DBMS_OUTPUT.PUT_LINE('   ' || VARID || ' | ' || VARNOMBRE || ' | ' || VARPRECIO);   -- imprime la fila
        VARFILAS := VARFILAS + 1;                                   -- cuenta la fila
    END LOOP;
    CLOSE VARCURSOR;                                                -- cierra el cursor
    verificar('el patron encontro el producto de prueba (' || VARFILAS || ' fila)', VARFILAS = 1);
    BEGIN                                                           -- patron nulo debe fallar
        pkg_consultas_regex.buscar_productos(NULL, VARCURSOR);
    EXCEPTION WHEN OTHERS THEN VARCODE := SQLCODE;                  -- captura el codigo de error
    END;
    verificar('patron NULL rechazado con ORA' || VARCODE, VARCODE = -20005);

    -- ---------- Consulta 3: codigos_postales_invalidos ----------
    DBMS_OUTPUT.PUT_LINE('=== 3. pkg_consultas_regex.codigos_postales_invalidos ===');
    pkg_consultas_regex.codigos_postales_invalidos(VARCURSOR);      -- llama al procedimiento
    LOOP                                                            -- recorre el cursor fila por fila
        FETCH VARCURSOR INTO VARID, VARNOMBRE, VARTEXTO1, VARTEXTO2;   -- lee id, usuario, provincia y codigo postal
        EXIT WHEN VARCURSOR%NOTFOUND;                               -- sale cuando ya no hay filas
        DBMS_OUTPUT.PUT_LINE('   ' || VARID || ' | ' || VARNOMBRE || ' | ' || VARTEXTO1 || ' | ' || VARTEXTO2);   -- imprime la fila
        IF VARTEXTO2 = '12AB' THEN VARPOSTAL := TRUE; END IF;       -- marca si aparece el codigo malo de prueba
    END LOOP;
    CLOSE VARCURSOR;                                                -- cierra el cursor
    verificar('se detecto el codigo postal 12AB', VARPOSTAL);

    -- ---------- Consulta 4: mensajes_con_telefono ----------
    DBMS_OUTPUT.PUT_LINE('=== 4. pkg_consultas_regex.mensajes_con_telefono ===');
    pkg_consultas_regex.mensajes_con_telefono(VARCURSOR);           -- llama al procedimiento
    LOOP                                                            -- recorre el cursor fila por fila
        FETCH VARCURSOR INTO VARID, VARNOMBRE, VARTEXTO1, VARTEXTO2;   -- lee id, remitente, correo y telefono
        EXIT WHEN VARCURSOR%NOTFOUND;                               -- sale cuando ya no hay filas
        DBMS_OUTPUT.PUT_LINE('   ' || VARID || ' | ' || VARNOMBRE || ' | ' || VARTEXTO1 || ' | ' || VARTEXTO2);   -- imprime la fila
        IF VARTEXTO2 = '8888-1234' THEN VARTELEF := TRUE; END IF;   -- marca si aparece el telefono de prueba
    END LOOP;
    CLOSE VARCURSOR;                                                -- cierra el cursor
    verificar('se extrajo el telefono 8888-1234', VARTELEF);

    -- ---------- Funcion: limpiar_espacios ----------
    DBMS_OUTPUT.PUT_LINE('=== 5. pkg_consultas_regex.limpiar_espacios ===');
    VARTEXTO := pkg_consultas_regex.limpiar_espacios('  Hola    mundo   desde   Oracle  ');   -- texto con espacios de sobra
    verificar('resultado: [' || VARTEXTO || ']', VARTEXTO = 'Hola mundo desde Oracle');

    -- ---------- Limpieza ----------
    DBMS_OUTPUT.PUT_LINE('=== 6. LIMPIEZA ===');
    DELETE FROM direccion_envio WHERE senas_exactas LIKE 'ZZ_REGEX%';   -- borra la direccion de prueba
    DELETE FROM mensaje_contacto WHERE asunto = 'ZZ_REGEX';             -- borra el mensaje de prueba
    DELETE FROM producto WHERE nombre_producto LIKE 'ZZ_REGEX%';        -- borra el producto de prueba
    DELETE FROM usuario WHERE correo LIKE 'trigger.regex%';             -- borra los usuarios de prueba
    COMMIT;                                                             -- confirma la limpieza
    DBMS_OUTPUT.PUT_LINE('   datos de prueba eliminados');

    IF VARFALLOS = 0 THEN                                               -- resumen final
        DBMS_OUTPUT.PUT_LINE('PRUEBAS DE CONSULTAS REGEX COMPLETADAS SIN FALLOS');
    ELSE
        DBMS_OUTPUT.PUT_LINE('PRUEBAS DE CONSULTAS REGEX CON ' || VARFALLOS || ' FALLO(S)');
    END IF;
END;
/
