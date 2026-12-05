package HeyArtcraftWeb.Repository;

import HeyArtcraftWeb.Domain.Categoria;
import HeyArtcraftWeb.Domain.Opcion;
import HeyArtcraftWeb.Domain.Producto;
import java.math.BigDecimal;
import java.sql.Types;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.stream.Collectors;
import oracle.jdbc.OracleTypes;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.RowMapper;
import org.springframework.jdbc.core.SqlOutParameter;
import org.springframework.jdbc.core.SqlParameter;
import org.springframework.jdbc.core.namedparam.MapSqlParameterSource;
import org.springframework.jdbc.core.simple.SimpleJdbcCall;
import org.springframework.stereotype.Repository;

/** Productos con sus tamanos y materiales: solo llama a procedimientos/funciones de los paquetes. */
@Repository
public class ProductoRepository {

    /** Valor que devuelve sp_obtener_producto cuando el id no existe. */
    private static final String NO_EXISTE = "N/A";

    /** Cuantos productos se muestran como destacados en el inicio (la BD no tiene ese campo). */
    private static final int CANTIDAD_DESTACADOS = 4;

    private static final RowMapper<Producto> MAPEO_LISTA = (rs, fila) -> {
        Producto producto = new Producto();
        producto.setId(rs.getInt("id_producto"));
        producto.setNombre(rs.getString("nombre_producto"));
        producto.setDescripcion(rs.getString("descripcion"));
        producto.setPrecio(rs.getBigDecimal("precio_base"));
        producto.setImagen(rs.getString("imagen_url"));
        Categoria categoria = new Categoria();
        categoria.setId(rs.getInt("id_categoria"));
        categoria.setNombre(rs.getString("nombre_categoria"));
        producto.setCategoria(categoria);
        return producto;
    };

    private static final RowMapper<Opcion> MAPEO_TAMANO = (rs, fila) -> new Opcion(
            rs.getInt("id_tamano"),
            rs.getString("descripcion_tamano"),
            rs.getBigDecimal("ajuste_precio"));

    private static final RowMapper<Opcion> MAPEO_MATERIAL = (rs, fila) -> new Opcion(
            rs.getInt("id_material"),
            rs.getString("nombre_material"),
            BigDecimal.ZERO);

    private static final RowMapper<Opcion> MAPEO_TAMANO_CATALOGO = (rs, fila) -> new Opcion(
            rs.getInt("id_tamano"),
            rs.getString("descripcion_tamano"),
            BigDecimal.ZERO);

    private static final RowMapper<Opcion> MAPEO_MATERIAL_CATALOGO = (rs, fila) -> new Opcion(
            rs.getInt("id_material"),
            rs.getString("nombre_material"),
            BigDecimal.ZERO);

    private static final RowMapper<Integer> MAPEO_ID_PRODUCTO_TAMANO =
            (rs, fila) -> rs.getInt("id_producto_tamano");

    private final SimpleJdbcCall fnPrecioFinal;
    private final SimpleJdbcCall spInsertar;
    private final SimpleJdbcCall spObtener;
    private final SimpleJdbcCall spActualizar;
    private final SimpleJdbcCall spEliminar;
    private final SimpleJdbcCall spListar;
    private final SimpleJdbcCall spListarCategoria;
    private final SimpleJdbcCall spListarTamanos;
    private final SimpleJdbcCall spListarIdsProductoTamano;
    private final SimpleJdbcCall spListarMateriales;
    private final SimpleJdbcCall spAsignarTamano;
    private final SimpleJdbcCall spEliminarTamano;
    private final SimpleJdbcCall spAsignarMaterial;
    private final SimpleJdbcCall spEliminarMaterial;
    private final SimpleJdbcCall spCatalogoTamanos;
    private final SimpleJdbcCall spCatalogoMateriales;

    public ProductoRepository(JdbcTemplate jdbc) {
        fnPrecioFinal = LlamadaBd.funcionNumerica(jdbc, "fn_precio_final",
                new SqlParameter("p_id_producto", Types.NUMERIC),
                new SqlParameter("p_id_tamano", Types.NUMERIC));

        spInsertar = LlamadaBd.procedimiento(jdbc, "sp_insertar_producto",
                new SqlParameter("p_id_categoria", Types.NUMERIC),
                new SqlParameter("p_nombre_producto", Types.VARCHAR),
                new SqlParameter("p_descripcion", Types.VARCHAR),
                new SqlParameter("p_precio_base", Types.NUMERIC),
                new SqlParameter("p_imagen_url", Types.VARCHAR),
                new SqlOutParameter("p_id_producto", Types.NUMERIC));

        spObtener = LlamadaBd.procedimiento(jdbc, "sp_obtener_producto",
                new SqlParameter("p_id_producto", Types.NUMERIC),
                new SqlOutParameter("p_id_categoria", Types.NUMERIC),
                new SqlOutParameter("p_nombre_producto", Types.VARCHAR),
                new SqlOutParameter("p_descripcion", Types.VARCHAR),
                new SqlOutParameter("p_precio_base", Types.NUMERIC),
                new SqlOutParameter("p_imagen_url", Types.VARCHAR),
                new SqlOutParameter("p_nombre_categoria", Types.VARCHAR));

        spActualizar = LlamadaBd.procedimiento(jdbc, "sp_actualizar_producto",
                new SqlParameter("p_id_producto", Types.NUMERIC),
                new SqlParameter("p_id_categoria", Types.NUMERIC),
                new SqlParameter("p_nombre_producto", Types.VARCHAR),
                new SqlParameter("p_descripcion", Types.VARCHAR),
                new SqlParameter("p_precio_base", Types.NUMERIC),
                new SqlParameter("p_imagen_url", Types.VARCHAR));

        spEliminar = LlamadaBd.procedimiento(jdbc, "sp_eliminar_producto",
                new SqlParameter("p_id_producto", Types.NUMERIC));

        spListar = LlamadaBd.procedimiento(jdbc, "sp_listar_productos",
                new SqlOutParameter("p_cursor", OracleTypes.CURSOR, MAPEO_LISTA));

        spListarCategoria = LlamadaBd.procedimiento(jdbc, "sp_listar_productos_categoria",
                new SqlParameter("p_id_categoria", Types.NUMERIC),
                new SqlOutParameter("p_cursor", OracleTypes.CURSOR, MAPEO_LISTA));

        spListarTamanos = LlamadaBd.procedimiento(jdbc, "sp_listar_producto_tamanos",
                new SqlParameter("p_id_producto", Types.NUMERIC),
                new SqlOutParameter("p_cursor", OracleTypes.CURSOR, MAPEO_TAMANO));

        spListarIdsProductoTamano = LlamadaBd.procedimiento(jdbc, "sp_listar_producto_tamanos",
                new SqlParameter("p_id_producto", Types.NUMERIC),
                new SqlOutParameter("p_cursor", OracleTypes.CURSOR, MAPEO_ID_PRODUCTO_TAMANO));

        spListarMateriales = LlamadaBd.procedimiento(jdbc, "sp_listar_producto_materiales",
                new SqlParameter("p_id_producto", Types.NUMERIC),
                new SqlOutParameter("p_cursor", OracleTypes.CURSOR, MAPEO_MATERIAL));

        spAsignarTamano = LlamadaBd.procedimiento(jdbc, "sp_asignar_producto_tamano",
                new SqlParameter("p_id_producto", Types.NUMERIC),
                new SqlParameter("p_id_tamano", Types.NUMERIC),
                new SqlParameter("p_ajuste_precio", Types.NUMERIC),
                new SqlOutParameter("p_id_producto_tamano", Types.NUMERIC));

        spEliminarTamano = LlamadaBd.procedimiento(jdbc, "sp_eliminar_producto_tamano",
                new SqlParameter("p_id_producto_tamano", Types.NUMERIC));

        spAsignarMaterial = LlamadaBd.procedimiento(jdbc, "sp_asignar_producto_material",
                new SqlParameter("p_id_producto", Types.NUMERIC),
                new SqlParameter("p_id_material", Types.NUMERIC));

        spEliminarMaterial = LlamadaBd.procedimiento(jdbc, "sp_eliminar_producto_material",
                new SqlParameter("p_id_producto", Types.NUMERIC),
                new SqlParameter("p_id_material", Types.NUMERIC));

        spCatalogoTamanos = LlamadaBd.procedimiento(jdbc, "sp_listar_tamanos",
                new SqlOutParameter("p_cursor", OracleTypes.CURSOR, MAPEO_TAMANO_CATALOGO));

        spCatalogoMateriales = LlamadaBd.procedimiento(jdbc, "sp_listar_materiales",
                new SqlOutParameter("p_cursor", OracleTypes.CURSOR, MAPEO_MATERIAL_CATALOGO));
    }

    /** Precio final (precio base + ajuste del tamano) calculado por pkg_funciones_catalogo. */
    public BigDecimal precioFinal(Integer idProducto, Integer idTamano) {
        return fnPrecioFinal.executeFunction(BigDecimal.class, new MapSqlParameterSource()
                .addValue("p_id_producto", idProducto)
                .addValue("p_id_tamano", idTamano));
    }

    public Optional<Producto> findById(Integer id) {
        Map<String, Object> salida = spObtener.execute(new MapSqlParameterSource("p_id_producto", id));
        String nombre = (String) salida.get("p_nombre_producto");
        if (nombre == null || NO_EXISTE.equals(nombre)) {
            return Optional.empty();
        }

        Producto producto = new Producto();
        producto.setId(id);
        producto.setNombre(nombre);
        producto.setDescripcion((String) salida.get("p_descripcion"));
        producto.setPrecio((BigDecimal) salida.get("p_precio_base"));
        producto.setImagen((String) salida.get("p_imagen_url"));

        Categoria categoria = new Categoria();
        categoria.setId(LlamadaBd.entero(salida.get("p_id_categoria")));
        categoria.setNombre((String) salida.get("p_nombre_categoria"));
        producto.setCategoria(categoria);

        List<Opcion> tamanos = LlamadaBd.lista(
                spListarTamanos.execute(new MapSqlParameterSource("p_id_producto", id)));
        List<Opcion> materiales = LlamadaBd.lista(
                spListarMateriales.execute(new MapSqlParameterSource("p_id_producto", id)));
        producto.setTamanos(tamanos);
        producto.setMateriales(materiales);
        producto.setTamanosDisponibles(
                tamanos.stream().map(Opcion::getNombre).collect(Collectors.joining(",")));
        return Optional.of(producto);
    }

    public List<Producto> findAll() {
        return LlamadaBd.lista(spListar.execute(new MapSqlParameterSource()));
    }

    public List<Producto> findByCategoria(Integer idCategoria) {
        return LlamadaBd.lista(spListarCategoria.execute(
                new MapSqlParameterSource("p_id_categoria", idCategoria)));
    }

    /** La BD no guarda "destacado": el inicio muestra los primeros productos del catalogo. */
    public List<Producto> findDestacados() {
        List<Producto> todos = findAll();
        return todos.subList(0, Math.min(CANTIDAD_DESTACADOS, todos.size()));
    }

    public Producto saveAndFlush(Producto producto) {
        Integer idCategoria = producto.getCategoria().getId();
        if (producto.getId() == null) {
            Map<String, Object> salida = spInsertar.execute(new MapSqlParameterSource()
                    .addValue("p_id_categoria", idCategoria)
                    .addValue("p_nombre_producto", producto.getNombre())
                    .addValue("p_descripcion", producto.getDescripcion())
                    .addValue("p_precio_base", producto.getPrecio())
                    .addValue("p_imagen_url", producto.getImagen()));
            producto.setId(LlamadaBd.entero(salida.get("p_id_producto")));
            asignarVariantesPorDefecto(producto.getId());
        } else {
            spActualizar.execute(new MapSqlParameterSource()
                    .addValue("p_id_producto", producto.getId())
                    .addValue("p_id_categoria", idCategoria)
                    .addValue("p_nombre_producto", producto.getNombre())
                    .addValue("p_descripcion", producto.getDescripcion())
                    .addValue("p_precio_base", producto.getPrecio())
                    .addValue("p_imagen_url", producto.getImagen()));
        }
        return producto;
    }

    /** Quita sus variantes (tamanos y materiales) y luego el producto; falla si ya tiene pedidos. */
    public void deleteById(Integer id) {
        MapSqlParameterSource entrada = new MapSqlParameterSource("p_id_producto", id);

        List<Integer> idsProductoTamano = LlamadaBd.lista(spListarIdsProductoTamano.execute(entrada));
        for (Integer idProductoTamano : idsProductoTamano) {
            spEliminarTamano.execute(new MapSqlParameterSource("p_id_producto_tamano", idProductoTamano));
        }

        List<Opcion> materiales = LlamadaBd.lista(spListarMateriales.execute(entrada));
        for (Opcion material : materiales) {
            spEliminarMaterial.execute(new MapSqlParameterSource()
                    .addValue("p_id_producto", id)
                    .addValue("p_id_material", material.getId()));
        }

        spEliminar.execute(entrada);
    }

    /**
     * Un producto nuevo solo se puede comprar si tiene al menos un tamano y un material:
     * se le asignan todos los existentes (ajuste 0) y despues se afinan desde la BD.
     */
    private void asignarVariantesPorDefecto(Integer idProducto) {
        List<Opcion> tamanos = LlamadaBd.lista(spCatalogoTamanos.execute(new MapSqlParameterSource()));
        for (Opcion tamano : tamanos) {
            spAsignarTamano.execute(new MapSqlParameterSource()
                    .addValue("p_id_producto", idProducto)
                    .addValue("p_id_tamano", tamano.getId())
                    .addValue("p_ajuste_precio", BigDecimal.ZERO));
        }

        List<Opcion> materiales = LlamadaBd.lista(spCatalogoMateriales.execute(new MapSqlParameterSource()));
        for (Opcion material : materiales) {
            spAsignarMaterial.execute(new MapSqlParameterSource()
                    .addValue("p_id_producto", idProducto)
                    .addValue("p_id_material", material.getId()));
        }
    }
}
