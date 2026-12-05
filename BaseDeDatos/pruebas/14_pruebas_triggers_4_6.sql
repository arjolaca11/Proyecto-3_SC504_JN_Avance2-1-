SET SERVEROUTPUT ON;                                -- muestra lo que imprime DBMS_OUTPUT

-- Sesion sin DML paralelo (evita ORA-12860 en la conexion _high); el ROLLBACK evita ORA-12841
ROLLBACK;
ALTER SESSION DISABLE PARALLEL DML;

-- LIMPIEZA PREVIA: borra restos de una corrida anterior interrumpida
-- (se apaga trg_pedido_bd un momento porque los pedidos de prueba quedan Entregados)
BEGIN
    EXECUTE IMMEDIATE 'ALTER TRIGGER trg_pedido_bd DISABLE';      -- apaga el trigger de borrado de pedidos
    DELETE FROM pedido WHERE id_usuario IN (SELECT id_usuario FROM usuario WHERE correo LIKE 'trigger.prueba%@ejemplo.com');   -- borra pedidos de prueba
    DELETE FROM direccion_envio WHERE id_usuario IN (SELECT id_usuario FROM usuario WHERE correo LIKE 'trigger.prueba%@ejemplo.com');   -- borra direcciones de prueba
    DELETE FROM usuario WHERE correo LIKE 'trigger.prueba%@ejemplo.com';   -- borra usuarios de prueba
    DELETE FROM estado_pedido WHERE nombre_estado LIKE 'ZZ_TRG%';   -- borra estados de prueba
    COMMIT;                                                         -- confirma la limpieza
    EXECUTE IMMEDIATE 'ALTER TRIGGER trg_pedido_bd ENABLE';        -- vuelve a encender el trigger
END;
/

DECLARE
    VARU1      NUMBER;                  -- usuario de prueba 1
    VARU2      NUMBER;                  -- usuario de prueba 2
    VARDIR1    NUMBER;                  -- direccion del usuario 1 (la que usa el pedido)
    VARDIR1B   NUMBER;                  -- segunda direccion del usuario 1 (sin pedidos)
    VARDIR2    NUMBER;                  -- direccion del usuario 2
    VARP1      NUMBER;                  -- pedido principal de la prueba
    VARP2      NUMBER;                  -- pedido Pendiente que si se puede borrar
    VARP3      NUMBER;                  -- pedido con el estado de prueba en uso
    VARE_PEND  NUMBER;                  -- id del estado Pendiente
    VARE_ENV   NUMBER;                  -- id del estado Enviado
    VARE_ENT   NUMBER;                  -- id del estado Entregado
    VARE_USO   NUMBER;                  -- id del estado de prueba que tiene un pedido
    VARE_LIBRE NUMBER;                  -- id del estado de prueba sin pedidos
    VARCODE    NUMBER;                  -- codigo de error capturado (0 = no hubo error)
    VARMSG     VARCHAR2(500);           -- mensaje de error capturado
    VARTEXTO   VARCHAR2(300);           -- texto leido de la tabla para comparar
    VARFECHA   DATE;                    -- fecha leida de la tabla para comparar
    VARFALLOS  NUMBER := 0;             -- cuenta cuantas verificaciones fallaron

    PROCEDURE verificar(p_desc VARCHAR2, p_ok BOOLEAN) IS          -- imprime [OK] o [FALLO]
    BEGIN
        IF p_ok THEN                                                -- si la condicion se cumple
            DBMS_OUTPUT.PUT_LINE('   [OK] ' || p_desc);             -- imprime OK
        ELSE                                                        -- si no se cumple
            DBMS_OUTPUT.PUT_LINE('   [FALLO] ' || p_desc);          -- imprime FALLO
            VARFALLOS := VARFALLOS + 1;                             -- suma un fallo
        END IF;
    END;

    PROCEDURE verificar_error(p_desc VARCHAR2, p_esperado NUMBER) IS   -- compara el error capturado con el esperado
    BEGIN
        verificar(p_desc || ' -> ORA' || VARCODE || ': ' || SUBSTR(VARMSG, INSTR(VARMSG, ':') + 2, 90), VARCODE = p_esperado);   -- OK solo si el codigo es el esperado
        VARCODE := 0;                                               -- reinicia el codigo para la siguiente prueba
    END;
BEGIN
    VARCODE := 0;                                                   -- empieza sin errores

    -- Datos de apoyo (DML directo, solo para pruebas)
    SELECT id_estado INTO VARE_PEND FROM estado_pedido WHERE nombre_estado = 'Pendiente';   -- id de Pendiente
    SELECT id_estado INTO VARE_ENV  FROM estado_pedido WHERE nombre_estado = 'Enviado';     -- id de Enviado
    SELECT id_estado INTO VARE_ENT  FROM estado_pedido WHERE nombre_estado = 'Entregado';   -- id de Entregado
    INSERT INTO usuario (id_usuario, nombre, correo, contrasena)    -- usuario de prueba 1
        VALUES (seq_usuario.NEXTVAL, 'Prueba Trigger Uno', 'trigger.prueba1@ejemplo.com', 'x') RETURNING id_usuario INTO VARU1;
    INSERT INTO usuario (id_usuario, nombre, correo, contrasena)    -- usuario de prueba 2
        VALUES (seq_usuario.NEXTVAL, 'Prueba Trigger Dos', 'trigger.prueba2@ejemplo.com', 'x') RETURNING id_usuario INTO VARU2;

    DBMS_OUTPUT.PUT_LINE('=== 1. trg_direccion_bi: normaliza la direccion al insertar ===');
    INSERT INTO direccion_envio (id_direccion, id_usuario, provincia, canton, distrito, senas_exactas, codigo_postal)   -- inserta con espacios y mayusculas
        VALUES (seq_direccion_envio.NEXTVAL, VARU1, '  SAN JOSE ', ' escazu ', 'SAN RAFAEL', '  ZZ_TRG casa azul  ', ' 10201 ')
        RETURNING id_direccion INTO VARDIR1;
    SELECT provincia || '|' || canton || '|' || distrito || '|' || senas_exactas || '|' || codigo_postal   -- lee lo que quedo guardado
      INTO VARTEXTO FROM direccion_envio WHERE id_direccion = VARDIR1;
    verificar('textos normalizados: ' || VARTEXTO, VARTEXTO = 'San Jose|Escazu|San Rafael|ZZ_TRG casa azul|10201');
    INSERT INTO direccion_envio (id_direccion, id_usuario, provincia, canton, distrito, senas_exactas)   -- segunda direccion del usuario 1
        VALUES (seq_direccion_envio.NEXTVAL, VARU1, 'Heredia', 'Santo Domingo', 'Santo Tomas', 'ZZ_TRG casa verde')
        RETURNING id_direccion INTO VARDIR1B;
    INSERT INTO direccion_envio (id_direccion, id_usuario, provincia, canton, distrito, senas_exactas)   -- direccion del usuario 2
        VALUES (seq_direccion_envio.NEXTVAL, VARU2, 'Alajuela', 'Alajuela', 'San Jose', 'ZZ_TRG casa roja')
        RETURNING id_direccion INTO VARDIR2;

    DBMS_OUTPUT.PUT_LINE('=== 2. trg_pedido_bi: monto, direccion del usuario y fecha ===');
    BEGIN                                                           -- intenta insertar un pedido con monto negativo
        INSERT INTO pedido (id_pedido, id_usuario, id_estado, id_direccion, monto_total)
            VALUES (seq_pedido.NEXTVAL, VARU1, VARE_PEND, VARDIR1, -5);
    EXCEPTION WHEN OTHERS THEN VARCODE := SQLCODE; VARMSG := SQLERRM;   -- captura el error
    END;
    verificar_error('monto negativo rechazado', -20111);
    BEGIN                                                           -- intenta usar la direccion de otro usuario
        INSERT INTO pedido (id_pedido, id_usuario, id_estado, id_direccion, monto_total)
            VALUES (seq_pedido.NEXTVAL, VARU1, VARE_PEND, VARDIR2, 0);
    EXCEPTION WHEN OTHERS THEN VARCODE := SQLCODE; VARMSG := SQLERRM;
    END;
    verificar_error('direccion de otro usuario rechazada', -20112);
    INSERT INTO pedido (id_pedido, id_usuario, id_estado, id_direccion, fecha_pedido, monto_total)   -- pedido valido con fecha NULL
        VALUES (seq_pedido.NEXTVAL, VARU1, VARE_PEND, VARDIR1, NULL, 100) RETURNING id_pedido INTO VARP1;
    SELECT fecha_pedido INTO VARFECHA FROM pedido WHERE id_pedido = VARP1;   -- lee la fecha guardada
    verificar('pedido valido: la fecha nula se completo con SYSDATE', VARFECHA IS NOT NULL);

    DBMS_OUTPUT.PUT_LINE('=== 3. trg_estado_bu: renombrar estados ===');
    INSERT INTO estado_pedido (id_estado, nombre_estado) VALUES (seq_estado_pedido.NEXTVAL, 'ZZ_TRG_LIBRE') RETURNING id_estado INTO VARE_LIBRE;   -- estado sin pedidos
    INSERT INTO estado_pedido (id_estado, nombre_estado) VALUES (seq_estado_pedido.NEXTVAL, 'ZZ_TRG_USO') RETURNING id_estado INTO VARE_USO;       -- estado que tendra un pedido
    INSERT INTO pedido (id_pedido, id_usuario, id_estado, id_direccion, monto_total)   -- pedido con el estado de prueba
        VALUES (seq_pedido.NEXTVAL, VARU1, VARE_USO, VARDIR1, 0) RETURNING id_pedido INTO VARP3;
    BEGIN                                                           -- renombra el estado sin pedidos (debe pasar)
        UPDATE estado_pedido SET nombre_estado = 'ZZ_TRG_LIBRE2' WHERE id_estado = VARE_LIBRE;
    EXCEPTION WHEN OTHERS THEN VARCODE := SQLCODE; VARMSG := SQLERRM;
    END;
    verificar('renombrar un estado sin pedidos esta permitido', VARCODE = 0);
    BEGIN                                                           -- renombra el estado que tiene un pedido (debe fallar)
        UPDATE estado_pedido SET nombre_estado = 'ZZ_TRG_USO2' WHERE id_estado = VARE_USO;
    EXCEPTION WHEN OTHERS THEN VARCODE := SQLCODE; VARMSG := SQLERRM;
    END;
    verificar_error('renombrar un estado con pedidos rechazado', -20113);

    DBMS_OUTPUT.PUT_LINE('=== 4. trg_pedido_bu: cambios sobre un pedido ===');
    BEGIN                                                           -- intenta pasar el pedido a otro usuario
        UPDATE pedido SET id_usuario = VARU2 WHERE id_pedido = VARP1;
    EXCEPTION WHEN OTHERS THEN VARCODE := SQLCODE; VARMSG := SQLERRM;
    END;
    verificar_error('cambiar el dueno del pedido rechazado', -20115);
    UPDATE pedido SET id_estado = VARE_ENV WHERE id_pedido = VARP1; -- Pendiente -> Enviado (permitido por el trigger)
    BEGIN                                                           -- intenta cambiar la direccion de un pedido Enviado
        UPDATE pedido SET id_direccion = VARDIR1B WHERE id_pedido = VARP1;
    EXCEPTION WHEN OTHERS THEN VARCODE := SQLCODE; VARMSG := SQLERRM;
    END;
    verificar_error('cambiar la direccion de un pedido Enviado rechazado', -20116);
    UPDATE pedido SET id_estado = VARE_ENT WHERE id_pedido = VARP1; -- Enviado -> Entregado (permitido por el trigger)
    BEGIN                                                           -- intenta modificar un pedido Entregado
        UPDATE pedido SET monto_total = 999 WHERE id_pedido = VARP1;
    EXCEPTION WHEN OTHERS THEN VARCODE := SQLCODE; VARMSG := SQLERRM;
    END;
    verificar_error('modificar un pedido Entregado rechazado', -20114);

    DBMS_OUTPUT.PUT_LINE('=== 5. trg_direccion_bd: borrar direcciones ===');
    BEGIN                                                           -- intenta borrar una direccion con pedidos
        DELETE FROM direccion_envio WHERE id_direccion = VARDIR1;
    EXCEPTION WHEN OTHERS THEN VARCODE := SQLCODE; VARMSG := SQLERRM;
    END;
    verificar_error('borrar una direccion con pedidos rechazado', -20117);
    BEGIN                                                           -- borra una direccion sin pedidos (debe pasar)
        DELETE FROM direccion_envio WHERE id_direccion = VARDIR1B;
    EXCEPTION WHEN OTHERS THEN VARCODE := SQLCODE; VARMSG := SQLERRM;
    END;
    verificar('borrar una direccion sin pedidos esta permitido', VARCODE = 0);

    DBMS_OUTPUT.PUT_LINE('=== 6. trg_pedido_bd: borrar pedidos ===');
    BEGIN                                                           -- intenta borrar el pedido Entregado
        DELETE FROM pedido WHERE id_pedido = VARP1;
    EXCEPTION WHEN OTHERS THEN VARCODE := SQLCODE; VARMSG := SQLERRM;
    END;
    verificar_error('borrar un pedido Entregado rechazado', -20118);
    INSERT INTO pedido (id_pedido, id_usuario, id_estado, id_direccion, monto_total)   -- pedido Pendiente nuevo
        VALUES (seq_pedido.NEXTVAL, VARU1, VARE_PEND, VARDIR1, 0) RETURNING id_pedido INTO VARP2;
    BEGIN                                                           -- borra el pedido Pendiente (debe pasar)
        DELETE FROM pedido WHERE id_pedido = VARP2;
    EXCEPTION WHEN OTHERS THEN VARCODE := SQLCODE; VARMSG := SQLERRM;
    END;
    verificar('borrar un pedido Pendiente esta permitido', VARCODE = 0);

    DBMS_OUTPUT.PUT_LINE('=== 7. LIMPIEZA ===');
    COMMIT;                                                         -- confirma antes del DDL
    EXECUTE IMMEDIATE 'ALTER TRIGGER trg_pedido_bd DISABLE';        -- los pedidos de prueba quedaron Entregados: se apaga el trigger para limpiar
    DELETE FROM pedido WHERE id_usuario IN (VARU1, VARU2);          -- borra los pedidos de prueba
    DELETE FROM direccion_envio WHERE id_usuario IN (VARU1, VARU2); -- borra las direcciones de prueba
    DELETE FROM usuario WHERE id_usuario IN (VARU1, VARU2);         -- borra los usuarios de prueba
    DELETE FROM estado_pedido WHERE id_estado IN (VARE_LIBRE, VARE_USO);   -- borra los estados de prueba
    COMMIT;                                                         -- confirma la limpieza
    EXECUTE IMMEDIATE 'ALTER TRIGGER trg_pedido_bd ENABLE';         -- vuelve a encender el trigger
    DBMS_OUTPUT.PUT_LINE('   datos de prueba eliminados');

    IF VARFALLOS = 0 THEN                                           -- resumen final
        DBMS_OUTPUT.PUT_LINE('PRUEBAS DE TRIGGERS 4-6 COMPLETADAS SIN FALLOS');
    ELSE
        DBMS_OUTPUT.PUT_LINE('PRUEBAS DE TRIGGERS 4-6 CON ' || VARFALLOS || ' FALLO(S)');
    END IF;
END;
/
