SET SERVEROUTPUT ON;                                -- muestra lo que imprime DBMS_OUTPUT

-- Sesion sin DML paralelo (evita ORA-12860 en la conexion _high); el ROLLBACK evita ORA-12841
ROLLBACK;
ALTER SESSION DISABLE PARALLEL DML;

-- LIMPIEZA PREVIA: borra restos de una corrida anterior interrumpida
BEGIN
    DELETE FROM usuario_rol WHERE id_usuario IN (SELECT id_usuario FROM usuario WHERE correo LIKE 'trigger.prueba%@ejemplo.com');   -- asignaciones de prueba
    DELETE FROM usuario WHERE correo LIKE 'trigger.prueba%@ejemplo.com';   -- usuarios de prueba
    DELETE FROM rol WHERE nombre_rol LIKE 'ZZ_TRG%';                       -- roles de prueba
    COMMIT;                                                                -- confirma la limpieza
END;
/

DECLARE
    VARU1      NUMBER;                  -- usuario de prueba
    VARIDROL   NUMBER;                  -- rol de prueba
    VARROLCLI  NUMBER;                  -- id del rol CLIENTE
    VARROLADM  NUMBER;                  -- id del rol ADMIN
    VARADMIN   NUMBER;                  -- id del usuario admin@ejemplo.com
    VARCODE    NUMBER;                  -- codigo de error capturado (0 = no hubo error)
    VARMSG     VARCHAR2(500);           -- mensaje de error capturado
    VARTEXTO   VARCHAR2(300);           -- texto leido de la tabla para comparar
    VARFECHA1  DATE;                    -- fecha de registro antes del intento de cambio
    VARFECHA2  DATE;                    -- fecha de registro despues del intento de cambio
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
    SELECT id_rol INTO VARROLCLI FROM rol WHERE nombre_rol = 'CLIENTE';   -- id del rol CLIENTE
    SELECT id_rol INTO VARROLADM FROM rol WHERE nombre_rol = 'ADMIN';     -- id del rol ADMIN
    SELECT id_usuario INTO VARADMIN FROM usuario WHERE correo = 'admin@ejemplo.com';   -- id de la cuenta administradora

    DBMS_OUTPUT.PUT_LINE('=== 1. trg_rol_bi: nombre del rol (mayusculas y patron) ===');
    INSERT INTO rol (id_rol, nombre_rol) VALUES (seq_rol.NEXTVAL, '  zz_trg_rol ') RETURNING id_rol INTO VARIDROL;   -- nombre con espacios y minusculas
    SELECT nombre_rol INTO VARTEXTO FROM rol WHERE id_rol = VARIDROL;   -- lee lo que quedo guardado
    verificar('nombre normalizado: ' || VARTEXTO, VARTEXTO = 'ZZ_TRG_ROL');
    BEGIN                                                           -- intenta insertar un nombre con espacios en medio
        INSERT INTO rol (id_rol, nombre_rol) VALUES (seq_rol.NEXTVAL, 'zz trg rol');
    EXCEPTION WHEN OTHERS THEN VARCODE := SQLCODE; VARMSG := SQLERRM;   -- captura el error
    END;
    verificar_error('nombre de rol con espacios rechazado', -20101);

    DBMS_OUTPUT.PUT_LINE('=== 2. trg_usuario_bi: nombre, correo y patron del correo ===');
    INSERT INTO usuario (id_usuario, nombre, correo, contrasena)    -- nombre con espacios y correo con mayusculas
        VALUES (seq_usuario.NEXTVAL, '  Prueba Trigger  ', '  Trigger.Prueba1@Ejemplo.COM ', 'x') RETURNING id_usuario INTO VARU1;
    SELECT nombre || '|' || correo INTO VARTEXTO FROM usuario WHERE id_usuario = VARU1;   -- lee lo que quedo guardado
    verificar('usuario normalizado: ' || VARTEXTO, VARTEXTO = 'Prueba Trigger|trigger.prueba1@ejemplo.com');
    BEGIN                                                           -- correo sin arroba
        INSERT INTO usuario (id_usuario, nombre, correo, contrasena) VALUES (seq_usuario.NEXTVAL, 'Prueba', 'trigger.prueba2-sin-arroba', 'x');
    EXCEPTION WHEN OTHERS THEN VARCODE := SQLCODE; VARMSG := SQLERRM;
    END;
    verificar_error('correo sin arroba rechazado', -20102);
    BEGIN                                                           -- correo sin extension
        INSERT INTO usuario (id_usuario, nombre, correo, contrasena) VALUES (seq_usuario.NEXTVAL, 'Prueba', 'trigger.prueba3@ejemplo', 'x');
    EXCEPTION WHEN OTHERS THEN VARCODE := SQLCODE; VARMSG := SQLERRM;
    END;
    verificar_error('correo sin extension rechazado', -20102);

    DBMS_OUTPUT.PUT_LINE('=== 3. trg_rol_bu: renombrar roles ===');
    BEGIN                                                           -- renombra el rol de prueba (debe pasar)
        UPDATE rol SET nombre_rol = 'ZZ_TRG_ROL2' WHERE id_rol = VARIDROL;
    EXCEPTION WHEN OTHERS THEN VARCODE := SQLCODE; VARMSG := SQLERRM;
    END;
    verificar('renombrar un rol no base esta permitido', VARCODE = 0);
    SAVEPOINT sp_base;                                              -- punto de retorno por si el trigger no existiera
    BEGIN                                                           -- intenta renombrar ADMIN
        UPDATE rol SET nombre_rol = 'SUPERADMIN' WHERE id_rol = VARROLADM;
    EXCEPTION WHEN OTHERS THEN VARCODE := SQLCODE; VARMSG := SQLERRM;
    END;
    verificar_error('renombrar el rol base ADMIN rechazado', -20103);
    ROLLBACK TO SAVEPOINT sp_base;                                  -- deshace cualquier cambio accidental

    DBMS_OUTPUT.PUT_LINE('=== 4. trg_usuario_bu: fecha de registro y correo ===');
    SELECT fecha_registro INTO VARFECHA1 FROM usuario WHERE id_usuario = VARU1;   -- fecha antes del intento
    BEGIN                                                           -- intenta cambiar la fecha de registro
        UPDATE usuario SET fecha_registro = fecha_registro - 1 WHERE id_usuario = VARU1;
    EXCEPTION WHEN OTHERS THEN VARCODE := SQLCODE; VARMSG := SQLERRM;
    END;
    verificar_error('cambiar la fecha de registro rechazado', -20105);
    SELECT fecha_registro INTO VARFECHA2 FROM usuario WHERE id_usuario = VARU1;   -- fecha despues del intento
    verificar('la fecha de registro quedo igual', VARFECHA1 = VARFECHA2);
    BEGIN                                                           -- intenta poner un correo invalido
        UPDATE usuario SET correo = 'malo' WHERE id_usuario = VARU1;
    EXCEPTION WHEN OTHERS THEN VARCODE := SQLCODE; VARMSG := SQLERRM;
    END;
    verificar_error('correo invalido en UPDATE rechazado', -20104);
    UPDATE usuario SET nombre = '  Prueba Editado ', correo = ' TRIGGER.Prueba1@Ejemplo.com ' WHERE id_usuario = VARU1;   -- cambio valido con espacios y mayusculas
    SELECT nombre || '|' || correo INTO VARTEXTO FROM usuario WHERE id_usuario = VARU1;   -- lee lo que quedo guardado
    verificar('UPDATE valido normalizado: ' || VARTEXTO, VARTEXTO = 'Prueba Editado|trigger.prueba1@ejemplo.com');
    BEGIN                                                           -- cambiar solo la contrasena no dispara el trigger
        UPDATE usuario SET contrasena = 'otra_clave' WHERE id_usuario = VARU1;
    EXCEPTION WHEN OTHERS THEN VARCODE := SQLCODE; VARMSG := SQLERRM;
    END;
    verificar('cambiar la contrasena esta permitido', VARCODE = 0);

    DBMS_OUTPUT.PUT_LINE('=== 5. trg_rol_bd: borrar roles ===');
    SAVEPOINT sp_base2;                                             -- punto de retorno por si el trigger no existiera
    BEGIN                                                           -- intenta borrar el rol CLIENTE
        DELETE FROM rol WHERE id_rol = VARROLCLI;
    EXCEPTION WHEN OTHERS THEN VARCODE := SQLCODE; VARMSG := SQLERRM;
    END;
    verificar_error('borrar el rol base CLIENTE rechazado', -20106);
    ROLLBACK TO SAVEPOINT sp_base2;                                 -- deshace cualquier cambio accidental
    BEGIN                                                           -- borra el rol de prueba (debe pasar)
        DELETE FROM rol WHERE id_rol = VARIDROL;
    EXCEPTION WHEN OTHERS THEN VARCODE := SQLCODE; VARMSG := SQLERRM;
    END;
    verificar('borrar un rol no base esta permitido', VARCODE = 0);

    DBMS_OUTPUT.PUT_LINE('=== 6. trg_usuario_rol_bd: quitar roles ===');
    SAVEPOINT sp_base3;                                             -- punto de retorno por si el trigger no existiera
    BEGIN                                                           -- intenta quitarle ADMIN a la cuenta principal
        DELETE FROM usuario_rol WHERE id_usuario = VARADMIN AND id_rol = VARROLADM;
    EXCEPTION WHEN OTHERS THEN VARCODE := SQLCODE; VARMSG := SQLERRM;
    END;
    verificar_error('quitar ADMIN a la cuenta principal rechazado', -20107);
    ROLLBACK TO SAVEPOINT sp_base3;                                 -- deshace cualquier cambio accidental
    INSERT INTO usuario_rol (id_usuario, id_rol) VALUES (VARU1, VARROLCLI);   -- asigna CLIENTE al usuario de prueba
    BEGIN                                                           -- le quita el rol (debe pasar)
        DELETE FROM usuario_rol WHERE id_usuario = VARU1 AND id_rol = VARROLCLI;
    EXCEPTION WHEN OTHERS THEN VARCODE := SQLCODE; VARMSG := SQLERRM;
    END;
    verificar('quitar un rol a un usuario normal esta permitido', VARCODE = 0);

    DBMS_OUTPUT.PUT_LINE('=== 7. LIMPIEZA ===');
    DELETE FROM usuario_rol WHERE id_usuario = VARU1;               -- borra las asignaciones de prueba
    DELETE FROM usuario WHERE id_usuario = VARU1;                   -- borra el usuario de prueba
    DELETE FROM rol WHERE nombre_rol LIKE 'ZZ_TRG%';                -- borra los roles de prueba
    COMMIT;                                                         -- confirma la limpieza
    DBMS_OUTPUT.PUT_LINE('   datos de prueba eliminados');

    IF VARFALLOS = 0 THEN                                           -- resumen final
        DBMS_OUTPUT.PUT_LINE('PRUEBAS DE TRIGGERS 1-3 COMPLETADAS SIN FALLOS');
    ELSE
        DBMS_OUTPUT.PUT_LINE('PRUEBAS DE TRIGGERS 1-3 CON ' || VARFALLOS || ' FALLO(S)');
    END IF;
END;
/
