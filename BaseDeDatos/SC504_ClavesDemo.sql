-- ============================================================================
-- SC-504 Lenguajes de Base de Datos - Proyecto integrador - Grupo 3 - ENTREGA FINAL
-- SC504_ClavesDemo.sql: contrasenas de demostracion para iniciar sesion en la aplicacion web
-- Requiere: SC504_EntregaFinal.sql ya ejecutado (usa pkg_usuario).
-- Las contrasenas semilla del script principal estan en texto plano; la aplicacion usa BCrypt,
-- por eso este script las reemplaza por hashes BCrypt. Contrasena de demostracion de los 3 usuarios: Demo2026!
-- Como ejecutarlo: conectado como PROYECTO_SC504 en SQL Developer, Run Script (F5).
-- No crea objetos: solo llama procedimientos del paquete pkg_usuario.
-- ============================================================================
SET DEFINE OFF                                      -- evita que SQL Developer interprete el simbolo $ de los hashes como variable
SET SERVEROUTPUT ON                                 -- activa la salida de DBMS_OUTPUT para ver los mensajes

DECLARE                                             -- inicia el bloque anonimo
    -- Procedimiento local: busca al usuario por correo y le asigna el hash indicado
    PROCEDURE asignar_clave (                       -- declara el procedimiento local
        p_correo IN usuario.correo%TYPE,            -- correo del usuario a actualizar
        p_hash   IN usuario.contrasena%TYPE         -- hash BCrypt que se guardara como contrasena
    ) IS                                            -- inicio de la parte declarativa del procedimiento local
        var_id_usuario usuario.id_usuario%TYPE;     -- id del usuario encontrado
        var_nombre     usuario.nombre%TYPE;         -- nombre del usuario encontrado (no se usa, pero el procedimiento lo devuelve)
        var_contrasena usuario.contrasena%TYPE;     -- contrasena actual (no se usa, pero el procedimiento la devuelve)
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
