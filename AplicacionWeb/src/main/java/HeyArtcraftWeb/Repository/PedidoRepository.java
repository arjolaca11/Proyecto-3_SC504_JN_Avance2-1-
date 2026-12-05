package HeyArtcraftWeb.Repository;

import HeyArtcraftWeb.Domain.DetallePedido;
import HeyArtcraftWeb.Domain.Pedido;
import HeyArtcraftWeb.Domain.Producto;
import HeyArtcraftWeb.Domain.Usuario;
import java.math.BigDecimal;
import java.sql.Types;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import oracle.jdbc.OracleTypes;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.RowMapper;
import org.springframework.jdbc.core.SqlOutParameter;
import org.springframework.jdbc.core.SqlParameter;
import org.springframework.jdbc.core.namedparam.MapSqlParameterSource;
import org.springframework.jdbc.core.simple.SimpleJdbcCall;
import org.springframework.stereotype.Repository;

/** Pedidos y sus lineas: solo llama a pkg_pedido, pkg_detalle_pedido y pkg_funciones_compra. */
@Repository
public class PedidoRepository {

    /** Fila de sp_listar_pedidos / _usuario / _estado. */
    private static final RowMapper<Pedido> MAPEO_PEDIDO = (rs, fila) -> {
        Pedido pedido = new Pedido();
        pedido.setId(rs.getInt("id_pedido"));

        Usuario cliente = new Usuario();
        cliente.setIdUsuario(rs.getInt("id_usuario"));
        cliente.setNombre(rs.getString("nombre_usuario"));
        cliente.setCorreo(rs.getString("correo"));
        pedido.setUsuario(cliente);

        pedido.setEstado(rs.getString("nombre_estado"));
        pedido.setIdDireccion(rs.getInt("id_direccion"));
        pedido.setDireccion(rs.getString("provincia") + ", "
                + rs.getString("canton") + ", " + rs.getString("distrito"));
        pedido.setFechaCreacion(LlamadaBd.fecha(rs.getTimestamp("fecha_pedido")));
        pedido.setSubtotal(rs.getBigDecimal("monto_total"));
        pedido.setTotal(rs.getBigDecimal("monto_total"));
        return pedido;
    };

    /** Fila de sp_listar_detalles_pedido. */
    private static final RowMapper<DetallePedido> MAPEO_DETALLE = (rs, fila) -> {
        DetallePedido detalle = new DetallePedido();
        detalle.setId(rs.getInt("id_detalle"));

        Producto producto = new Producto();
        producto.setId(rs.getInt("id_producto"));
        producto.setNombre(rs.getString("nombre_producto"));
        detalle.setProducto(producto);

        detalle.setNombreProducto(rs.getString("nombre_producto"));
        detalle.setTamanoSeleccionado(rs.getString("descripcion_tamano"));
        detalle.setMaterialSeleccionado(rs.getString("nombre_material"));
        detalle.setCantidad(rs.getInt("cantidad"));
        detalle.setPrecioUnitario(rs.getBigDecimal("precio_unitario"));
        detalle.setTextoPersonalizado(rs.getString("texto_personalizado"));
        return detalle;
    };

    private final SimpleJdbcCall fnEstadoId;
    private final SimpleJdbcCall spInsertar;
    private final SimpleJdbcCall spObtener;
    private final SimpleJdbcCall spListarUsuario;
    private final SimpleJdbcCall spListarEstado;
    private final SimpleJdbcCall spCambiarEstado;
    private final SimpleJdbcCall spCancelar;
    private final SimpleJdbcCall spEliminar;
    private final SimpleJdbcCall spAgregarDetalle;
    private final SimpleJdbcCall spListarDetalles;

    public PedidoRepository(JdbcTemplate jdbc) {
        fnEstadoId = LlamadaBd.funcionNumerica(jdbc, "fn_estado_id",
                new SqlParameter("p_nombre", Types.VARCHAR));

        spInsertar = LlamadaBd.procedimiento(jdbc, "sp_insertar_pedido",
                new SqlParameter("p_id_usuario", Types.NUMERIC),
                new SqlParameter("p_id_direccion", Types.NUMERIC),
                new SqlOutParameter("p_id_pedido", Types.NUMERIC));

        spObtener = LlamadaBd.procedimiento(jdbc, "sp_obtener_pedido",
                new SqlParameter("p_id_pedido", Types.NUMERIC),
                new SqlOutParameter("p_id_usuario", Types.NUMERIC),
                new SqlOutParameter("p_id_estado", Types.NUMERIC),
                new SqlOutParameter("p_nombre_estado", Types.VARCHAR),
                new SqlOutParameter("p_id_direccion", Types.NUMERIC),
                new SqlOutParameter("p_fecha_pedido", Types.TIMESTAMP),
                new SqlOutParameter("p_monto_total", Types.NUMERIC));

        spListarUsuario = LlamadaBd.procedimiento(jdbc, "sp_listar_pedidos_usuario",
                new SqlParameter("p_id_usuario", Types.NUMERIC),
                new SqlOutParameter("p_cursor", OracleTypes.CURSOR, MAPEO_PEDIDO));

        spListarEstado = LlamadaBd.procedimiento(jdbc, "sp_listar_pedidos_estado",
                new SqlParameter("p_id_estado", Types.NUMERIC),
                new SqlOutParameter("p_cursor", OracleTypes.CURSOR, MAPEO_PEDIDO));

        spCambiarEstado = LlamadaBd.procedimiento(jdbc, "sp_cambiar_estado_pedido",
                new SqlParameter("p_id_pedido", Types.NUMERIC),
                new SqlParameter("p_id_estado", Types.NUMERIC),
                new SqlOutParameter("p_id_factura", Types.NUMERIC));

        spCancelar = LlamadaBd.procedimiento(jdbc, "sp_cancelar_pedido",
                new SqlParameter("p_id_pedido", Types.NUMERIC),
                new SqlParameter("p_id_usuario", Types.NUMERIC));

        spEliminar = LlamadaBd.procedimiento(jdbc, "sp_eliminar_pedido",
                new SqlParameter("p_id_pedido", Types.NUMERIC));

        spAgregarDetalle = LlamadaBd.procedimiento(jdbc, "sp_agregar_detalle",
                new SqlParameter("p_id_pedido", Types.NUMERIC),
                new SqlParameter("p_id_producto", Types.NUMERIC),
                new SqlParameter("p_id_tamano", Types.NUMERIC),
                new SqlParameter("p_id_material", Types.NUMERIC),
                new SqlParameter("p_cantidad", Types.NUMERIC),
                new SqlParameter("p_texto", Types.VARCHAR),
                new SqlOutParameter("p_id_detalle", Types.NUMERIC));

        spListarDetalles = LlamadaBd.procedimiento(jdbc, "sp_listar_detalles_pedido",
                new SqlParameter("p_id_pedido", Types.NUMERIC),
                new SqlOutParameter("p_cursor", OracleTypes.CURSOR, MAPEO_DETALLE));
    }

    /** Id del estado por su nombre (pkg_funciones_compra.fn_estado_id). */
    public Integer idEstado(String nombreEstado) {
        BigDecimal id = fnEstadoId.executeFunction(BigDecimal.class,
                new MapSqlParameterSource("p_nombre", nombreEstado));
        return id == null ? null : id.intValue();
    }

    /** Crea un pedido Pendiente para el usuario con la direccion indicada. */
    public Integer insertar(Integer idUsuario, Integer idDireccion) {
        Map<String, Object> salida = spInsertar.execute(new MapSqlParameterSource()
                .addValue("p_id_usuario", idUsuario)
                .addValue("p_id_direccion", idDireccion));
        return LlamadaBd.entero(salida.get("p_id_pedido"));
    }

    public Integer agregarDetalle(Integer idPedido, Integer idProducto, Integer idTamano,
            Integer idMaterial, Integer cantidad, String texto) {
        Map<String, Object> salida = spAgregarDetalle.execute(new MapSqlParameterSource()
                .addValue("p_id_pedido", idPedido)
                .addValue("p_id_producto", idProducto)
                .addValue("p_id_tamano", idTamano)
                .addValue("p_id_material", idMaterial)
                .addValue("p_cantidad", cantidad)
                .addValue("p_texto", texto));
        return LlamadaBd.entero(salida.get("p_id_detalle"));
    }

    /** Cambia el estado; al pasar a Pagado la BD genera la factura y devuelve su id. */
    public Integer cambiarEstado(Integer idPedido, Integer idEstado) {
        Map<String, Object> salida = spCambiarEstado.execute(new MapSqlParameterSource()
                .addValue("p_id_pedido", idPedido)
                .addValue("p_id_estado", idEstado));
        return LlamadaBd.entero(salida.get("p_id_factura"));
    }

    public void cancelar(Integer idPedido, Integer idUsuarioDuenio) {
        spCancelar.execute(new MapSqlParameterSource()
                .addValue("p_id_pedido", idPedido)
                .addValue("p_id_usuario", idUsuarioDuenio));
    }

    public void eliminar(Integer idPedido) {
        spEliminar.execute(new MapSqlParameterSource("p_id_pedido", idPedido));
    }

    /** Pedido sin lineas; el usuario trae solo su id. Vacio si el pedido no existe. */
    public Optional<Pedido> findById(Integer id) {
        Map<String, Object> salida;
        try {
            salida = spObtener.execute(new MapSqlParameterSource("p_id_pedido", id));
        } catch (org.springframework.dao.DataAccessException e) {
            if (esNoExiste(e)) {
                return Optional.empty();
            }
            throw e;
        }

        Pedido pedido = new Pedido();
        pedido.setId(id);

        Usuario duenio = new Usuario();
        duenio.setIdUsuario(LlamadaBd.entero(salida.get("p_id_usuario")));
        pedido.setUsuario(duenio);

        pedido.setEstado((String) salida.get("p_nombre_estado"));
        pedido.setIdDireccion(LlamadaBd.entero(salida.get("p_id_direccion")));
        pedido.setFechaCreacion(LlamadaBd.fecha(salida.get("p_fecha_pedido")));
        BigDecimal monto = (BigDecimal) salida.get("p_monto_total");
        pedido.setSubtotal(monto);
        pedido.setTotal(monto);
        return Optional.of(pedido);
    }

    /** Pedido con sus lineas (sp_obtener_pedido + sp_listar_detalles_pedido). */
    public Optional<Pedido> findByIdConDetalle(Integer id) {
        Optional<Pedido> pedido = findById(id);
        pedido.ifPresent(this::cargarDetalles);
        return pedido;
    }

    public List<Pedido> listarPorUsuario(Integer idUsuario) {
        return LlamadaBd.lista(spListarUsuario.execute(
                new MapSqlParameterSource("p_id_usuario", idUsuario)));
    }

    public List<Pedido> listarPorEstado(Integer idEstado) {
        return LlamadaBd.lista(spListarEstado.execute(
                new MapSqlParameterSource("p_id_estado", idEstado)));
    }

    public void cargarDetalles(Pedido pedido) {
        List<DetallePedido> detalles = LlamadaBd.lista(spListarDetalles.execute(
                new MapSqlParameterSource("p_id_pedido", pedido.getId())));
        detalles.forEach(d -> d.setPedido(pedido));
        pedido.getDetalles().clear();
        pedido.getDetalles().addAll(detalles);
    }

    /** sp_obtener_pedido responde ORA-20002 cuando el pedido no existe. */
    private static boolean esNoExiste(Throwable error) {
        for (Throwable causa = error; causa != null; causa = causa.getCause()) {
            if (causa instanceof java.sql.SQLException sql && sql.getErrorCode() == 20002) {
                return true;
            }
        }
        return false;
    }
}
