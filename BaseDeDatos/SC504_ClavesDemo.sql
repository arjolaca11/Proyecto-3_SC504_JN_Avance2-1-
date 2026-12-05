-- SC-504 Lenguajes de Base de Datos - Proyecto integrador - Grupo 3 - ENTREGA FINAL
SET DEFINE OFF
-- activa la salida en pantalla
SET SERVEROUTPUT ON

DECLARE                                             -- inicia el bloque anonimo
    -- Procedimiento local: busca al usuario por correo y le asigna el hash indicado
    PROCEDURE asignar_clave (                       -- declara local
        p_correo IN usuario.correo%TYPE,            -- correo del usuario a actualizar
        p_hash   IN usuario.contrasena%TYPE         -- hash BCrypt que se guardara como contrasena
    ) IS                                            -- inicio de la parte declarativa del procedimiento local
        var_id_usuario usuario.id_usuario%TYPE;     -- id del usuario encontrado
        var_nombre     usuario.nombre%TYPE;         -- nombre del usuario encontrado
        var_contrasena usuario.contrasena%TYPE;     -- contrasena actual
    BEGIN                                           -- inicio del cuerpo del procedimiento local
        pkg_usuario.sp_usuario_obtener_correo(p_correo, var_id_usuario, var_nombre, var_contrasena);   -- busca al usuario por su correo

        IF var_id_usuario IS NULL THEN              -- si el correo no existe
            DBMS_OUTPUT.PUT_LINE('No existe: ' || p_correo);   -- avisa que no se encontro
        ELSE                                        -- si el usuario existe
            pkg_usuario.sp_usuario_cambiar_contrasena(var_id_usuario, p_hash);   -- guarda el hash BCrypt
            DBMS_OUTPUT.PUT_LINE('Clave actualizada: ' || p_correo);   -- confirma el cambio
        END IF;                                     -- fin del IF
    END;                                            -- fin del procedimiento local
BEGIN                                               -- inicio del bloque principal
    asignar_clave('admin@ejemplo.com',    '$2a$10$KSJzMKh9YeI3MasdBT0uFenu9Blnr4GjqcuQneNrc2j.p5.SUkn5e');   -- administrador
    asignar_clave('cliente1@ejemplo.com', '$2a$10$yUbAjaRyuWeaxHUNEKd4z.qtvnVMtpUcU/6P/TED8s692ZSKFoV1S');   -- primer cliente
    asignar_clave('cliente2@ejemplo.com', '$2a$10$pW5stNOygRRqVz1x1SVFRu0XJLKi9T5mRDwSu/qcMgPBzdt2I.bPC');   -- segundo cliente
END;                                                -- fin del bloque principal
/
