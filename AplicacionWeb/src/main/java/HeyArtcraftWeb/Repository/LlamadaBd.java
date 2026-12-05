package HeyArtcraftWeb.Repository;

import java.math.BigDecimal;
import java.sql.Timestamp;
import java.sql.Types;
import java.time.LocalDateTime;
import java.util.List;
import java.util.Map;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.SqlOutParameter;
import org.springframework.jdbc.core.SqlParameter;
import org.springframework.jdbc.core.simple.SimpleJdbcCall;

final class LlamadaBd {

    private LlamadaBd() {
    }

    /** Paquete de Oracle al que pertenece cada procedimiento/funcion (la logica vive en la BD). */
    private static final Map<String, String> PAQUETE = Map.ofEntries(
            Map.entry("fn_usuario_existe_correo", "pkg_funciones_usuarios"),
            Map.entry("fn_usuario_nombre", "pkg_funciones_usuarios"),
            Map.entry("fn_usuario_tiene_rol", "pkg_funciones_usuarios"),
            Map.entry("fn_direccion_cantidad", "pkg_funciones_usuarios"),
            Map.entry("fn_direccion_completa", "pkg_funciones_usuarios"),
            Map.entry("fn_calcular_iva", "pkg_funciones_usuarios"),
            Map.entry("fn_precio_final", "pkg_funciones_catalogo"),
            Map.entry("fn_existe_variante", "pkg_funciones_catalogo"),
            Map.entry("fn_contar_productos_categoria", "pkg_funciones_catalogo"),
            Map.entry("fn_estado_id", "pkg_funciones_compra"),
            Map.entry("fn_total_pedido", "pkg_funciones_compra"),
            Map.entry("fn_direccion_es_de_usuario", "pkg_funciones_compra"),
            Map.entry("fn_texto_valido", "pkg_funciones_compra"),
            Map.entry("fn_transicion_valida", "pkg_funciones_compra"),
            Map.entry("sp_rol_insertar", "pkg_rol"),
            Map.entry("sp_rol_actualizar", "pkg_rol"),
            Map.entry("sp_rol_eliminar", "pkg_rol"),
            Map.entry("sp_rol_listar", "pkg_rol"),
            Map.entry("sp_rol_obtener", "pkg_rol"),
            Map.entry("sp_usuario_insertar", "pkg_usuario"),
            Map.entry("sp_usuario_actualizar", "pkg_usuario"),
            Map.entry("sp_usuario_cambiar_contrasena", "pkg_usuario"),
            Map.entry("sp_usuario_eliminar", "pkg_usuario"),
            Map.entry("sp_usuario_listar", "pkg_usuario"),
            Map.entry("sp_usuario_obtener", "pkg_usuario"),
            Map.entry("sp_usuario_obtener_correo", "pkg_usuario"),
            Map.entry("sp_usuario_rol_insertar", "pkg_usuario_rol"),
            Map.entry("sp_usuario_rol_actualizar", "pkg_usuario_rol"),
            Map.entry("sp_usuario_rol_eliminar", "pkg_usuario_rol"),
            Map.entry("sp_usuario_rol_listar", "pkg_usuario_rol"),
            Map.entry("sp_usuario_rol_listar_usuario", "pkg_usuario_rol"),
            Map.entry("sp_direccion_insertar", "pkg_direccion_envio"),
            Map.entry("sp_direccion_actualizar", "pkg_direccion_envio"),
            Map.entry("sp_direccion_eliminar", "pkg_direccion_envio"),
            Map.entry("sp_direccion_listar", "pkg_direccion_envio"),
            Map.entry("sp_direccion_obtener", "pkg_direccion_envio"),
            Map.entry("sp_direccion_listar_usuario", "pkg_direccion_envio"),
            Map.entry("sp_factura_insertar", "pkg_factura"),
            Map.entry("sp_factura_generar", "pkg_factura"),
            Map.entry("sp_factura_actualizar", "pkg_factura"),
            Map.entry("sp_factura_eliminar", "pkg_factura"),
            Map.entry("sp_factura_listar", "pkg_factura"),
            Map.entry("sp_factura_obtener", "pkg_factura"),
            Map.entry("sp_factura_listar_usuario", "pkg_factura"),
            Map.entry("sp_mensaje_insertar", "pkg_mensaje_contacto"),
            Map.entry("sp_mensaje_actualizar", "pkg_mensaje_contacto"),
            Map.entry("sp_mensaje_eliminar", "pkg_mensaje_contacto"),
            Map.entry("sp_mensaje_listar", "pkg_mensaje_contacto"),
            Map.entry("sp_mensaje_obtener", "pkg_mensaje_contacto"),
            Map.entry("sp_reporte_usuarios_roles", "pkg_reportes_usuarios"),
            Map.entry("sp_reporte_usuarios_sin_dir", "pkg_reportes_usuarios"),
            Map.entry("sp_reporte_total_facturado", "pkg_reportes_usuarios"),
            Map.entry("sp_insertar_categoria", "pkg_categoria"),
            Map.entry("sp_obtener_categoria", "pkg_categoria"),
            Map.entry("sp_actualizar_categoria", "pkg_categoria"),
            Map.entry("sp_eliminar_categoria", "pkg_categoria"),
            Map.entry("sp_listar_categorias", "pkg_categoria"),
            Map.entry("sp_insertar_producto", "pkg_producto"),
            Map.entry("sp_obtener_producto", "pkg_producto"),
            Map.entry("sp_actualizar_producto", "pkg_producto"),
            Map.entry("sp_eliminar_producto", "pkg_producto"),
            Map.entry("sp_listar_productos", "pkg_producto"),
            Map.entry("sp_listar_productos_categoria", "pkg_producto"),
            Map.entry("sp_insertar_tamano", "pkg_tamano"),
            Map.entry("sp_obtener_tamano", "pkg_tamano"),
            Map.entry("sp_actualizar_tamano", "pkg_tamano"),
            Map.entry("sp_eliminar_tamano", "pkg_tamano"),
            Map.entry("sp_listar_tamanos", "pkg_tamano"),
            Map.entry("sp_insertar_material", "pkg_material"),
            Map.entry("sp_obtener_material", "pkg_material"),
            Map.entry("sp_actualizar_material", "pkg_material"),
            Map.entry("sp_eliminar_material", "pkg_material"),
            Map.entry("sp_listar_materiales", "pkg_material"),
            Map.entry("sp_asignar_producto_tamano", "pkg_producto_tamano"),
            Map.entry("sp_actualizar_producto_tamano", "pkg_producto_tamano"),
            Map.entry("sp_eliminar_producto_tamano", "pkg_producto_tamano"),
            Map.entry("sp_listar_producto_tamanos", "pkg_producto_tamano"),
            Map.entry("sp_listar_variantes", "pkg_producto_tamano"),
            Map.entry("sp_asignar_producto_material", "pkg_producto_material"),
            Map.entry("sp_eliminar_producto_material", "pkg_producto_material"),
            Map.entry("sp_listar_producto_materiales", "pkg_producto_material"),
            Map.entry("sp_reporte_catalogo_interno", "pkg_reportes_catalogo"),
            Map.entry("sp_insertar_estado_pedido", "pkg_estado_pedido"),
            Map.entry("sp_actualizar_estado_pedido", "pkg_estado_pedido"),
            Map.entry("sp_eliminar_estado_pedido", "pkg_estado_pedido"),
            Map.entry("sp_listar_estados_pedido", "pkg_estado_pedido"),
            Map.entry("sp_insertar_pedido", "pkg_pedido"),
            Map.entry("sp_obtener_pedido", "pkg_pedido"),
            Map.entry("sp_listar_pedidos", "pkg_pedido"),
            Map.entry("sp_listar_pedidos_usuario", "pkg_pedido"),
            Map.entry("sp_listar_pedidos_estado", "pkg_pedido"),
            Map.entry("sp_cambiar_estado_pedido", "pkg_pedido"),
            Map.entry("sp_cancelar_pedido", "pkg_pedido"),
            Map.entry("sp_eliminar_pedido", "pkg_pedido"),
            Map.entry("sp_agregar_detalle", "pkg_detalle_pedido"),
            Map.entry("sp_actualizar_detalle", "pkg_detalle_pedido"),
            Map.entry("sp_eliminar_detalle", "pkg_detalle_pedido"),
            Map.entry("sp_listar_detalles_pedido", "pkg_detalle_pedido"),
            Map.entry("sp_reporte_pedidos_por_estado", "pkg_reportes_compra"),
            Map.entry("sp_reporte_productos_vendidos", "pkg_reportes_compra")
    );

    /** Devuelve pkg.nombre; falla rapido si el nombre no existe en ningun paquete. */
    static String calificado(String nombre) {
        String paquete = PAQUETE.get(nombre);
        if (paquete == null) {
            throw new IllegalArgumentException("No existe en ningun paquete: " + nombre);
        }
        return paquete + "." + nombre;
    }

    static SimpleJdbcCall procedimiento(JdbcTemplate jdbc, String nombre, SqlParameter... parametros) {
        return new SimpleJdbcCall(jdbc)
                .withProcedureName(calificado(nombre))
                .withoutProcedureColumnMetaDataAccess()
                .declareParameters(parametros);
    }

    static SimpleJdbcCall funcionNumerica(JdbcTemplate jdbc, String nombre, SqlParameter... entradas) {
        return new SimpleJdbcCall(jdbc)
                .withFunctionName(calificado(nombre))
                .withoutProcedureColumnMetaDataAccess()
                .declareParameters(new SqlOutParameter("resultado", Types.NUMERIC))
                .declareParameters(entradas);
    }

    static boolean esVerdadero(BigDecimal resultado) {
        return resultado != null && resultado.intValue() == 1;
    }

    static Integer entero(Object valor) {
        return valor == null ? null : ((Number) valor).intValue();
    }

    static LocalDateTime fecha(Object valor) {
        return valor == null ? null : ((Timestamp) valor).toLocalDateTime();
    }

    @SuppressWarnings("unchecked")
    static <T> List<T> lista(Map<String, Object> salida) {
        return (List<T>) salida.get("p_cursor");
    }
}
