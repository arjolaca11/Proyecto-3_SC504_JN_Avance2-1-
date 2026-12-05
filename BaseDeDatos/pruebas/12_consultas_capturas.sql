SET SERVEROUTPUT ON;

-- Captura 1: usuario y servicio de la conexion
SELECT USER AS usuario, SYS_CONTEXT('USERENV', 'SERVICE_NAME') AS servicio, TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI') AS fecha FROM dual;

-- Captura 2: cantidad de objetos creados por tipo (esperado: 15 tablas, 13 secuencias, 8 vistas, 22 paquetes, 12 triggers)
SELECT object_type AS tipo, COUNT(*) AS cantidad
FROM user_objects
WHERE object_type IN ('TABLE', 'SEQUENCE', 'VIEW', 'PACKAGE', 'PACKAGE BODY', 'TRIGGER')
GROUP BY object_type
ORDER BY object_type;

-- Captura 3: estado de compilacion (no debe haber INVALID ni errores)
SELECT object_type AS tipo, status AS estado, COUNT(*) AS cantidad
FROM user_objects
WHERE object_type IN ('VIEW', 'PACKAGE', 'PACKAGE BODY', 'TRIGGER')
GROUP BY object_type, status
ORDER BY object_type;
SELECT name, type, line, text FROM user_errors;

-- Captura 4: filas por tabla
SELECT 'rol' AS tabla, COUNT(*) AS filas FROM rol
UNION ALL SELECT 'usuario',           COUNT(*) FROM usuario
UNION ALL SELECT 'usuario_rol',       COUNT(*) FROM usuario_rol
UNION ALL SELECT 'categoria',         COUNT(*) FROM categoria
UNION ALL SELECT 'producto',          COUNT(*) FROM producto
UNION ALL SELECT 'estado_pedido',     COUNT(*) FROM estado_pedido
UNION ALL SELECT 'tamano',            COUNT(*) FROM tamano
UNION ALL SELECT 'material',          COUNT(*) FROM material
UNION ALL SELECT 'producto_tamano',   COUNT(*) FROM producto_tamano
UNION ALL SELECT 'producto_material', COUNT(*) FROM producto_material
UNION ALL SELECT 'direccion_envio',   COUNT(*) FROM direccion_envio
UNION ALL SELECT 'pedido',            COUNT(*) FROM pedido
UNION ALL SELECT 'detalle_pedido',    COUNT(*) FROM detalle_pedido
UNION ALL SELECT 'factura',           COUNT(*) FROM factura
UNION ALL SELECT 'mensaje_contacto',  COUNT(*) FROM mensaje_contacto;

-- Captura 5: restricciones declaradas (llaves primarias, foraneas, unicas y check)
SELECT CASE constraint_type WHEN 'P' THEN 'Llave primaria' WHEN 'R' THEN 'Llave foranea'
                            WHEN 'U' THEN 'Unica' WHEN 'C' THEN 'Check' END AS tipo,
       COUNT(*) AS cantidad
FROM user_constraints
WHERE generated = 'USER NAME'
GROUP BY constraint_type
ORDER BY 1;

-- Captura 6: paquetes con la cantidad de procedimientos/funciones que contiene cada uno
SELECT p.object_name AS paquete, o.status AS estado, COUNT(*) AS miembros
FROM user_procedures p
INNER JOIN user_objects o ON o.object_name = p.object_name AND o.object_type = 'PACKAGE'
WHERE p.procedure_name IS NOT NULL
GROUP BY p.object_name, o.status
ORDER BY p.object_name;

-- Captura 7: detalle de los miembros de cada paquete (procedimientos y funciones)
SELECT p.object_name AS paquete, p.procedure_name AS miembro,
       CASE WHEN EXISTS (SELECT 1 FROM user_arguments a
                         WHERE a.package_name = p.object_name AND a.object_name = p.procedure_name
                           AND a.position = 0 AND a.argument_name IS NULL) THEN 'FUNCION' ELSE 'PROCEDIMIENTO' END AS tipo
FROM user_procedures p
WHERE p.procedure_name IS NOT NULL
ORDER BY p.object_name, p.procedure_name;

-- Captura 8: vistas y su estado
SELECT object_name AS vista, status AS estado FROM user_objects WHERE object_type = 'VIEW' ORDER BY object_name;

-- Captura 9: triggers por tabla, evento y momento
SELECT table_name AS tabla, trigger_name AS disparador, trigger_type AS tipo, triggering_event AS evento, status AS estado
FROM user_triggers
ORDER BY table_name, trigger_name;

-- Captura 10: ejemplo de un reporte con cursor (usuarios con su rol)
EXEC pkg_reportes_usuarios.sp_reporte_usuarios_roles;

-- Captura 11: ejemplo de consulta con expresion regular (correos agrupados por dominio)
VARIABLE rc REFCURSOR
EXEC pkg_consultas_regex.correos_por_dominio(:rc);
PRINT rc;

-- Captura 12: ejemplo de funcion (IVA sobre un subtotal)
SELECT pkg_funciones_usuarios.fn_calcular_iva(10000) AS iva_sobre_10000 FROM dual;
