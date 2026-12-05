package HeyArtcraftWeb.Repository;

import HeyArtcraftWeb.Domain.Categoria;
import HeyArtcraftWeb.Domain.Producto;
import java.sql.Types;
import java.util.ArrayList;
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

/** Categorias: solo llama a los procedimientos de pkg_categoria (sin SQL en Java). */
@Repository
public class CategoriaRepository {

    /** Valor que devuelve sp_obtener_categoria cuando el id no existe. */
    private static final String NO_EXISTE = "N/A";

    private static final RowMapper<Categoria> MAPEO = (rs, fila) -> {
        Categoria categoria = new Categoria();
        categoria.setId(rs.getInt("id_categoria"));
        categoria.setNombre(rs.getString("nombre_categoria"));
        return categoria;
    };

    private final SimpleJdbcCall spInsertar;
    private final SimpleJdbcCall spObtener;
    private final SimpleJdbcCall spActualizar;
    private final SimpleJdbcCall spEliminar;
    private final SimpleJdbcCall spListar;
    private final ProductoRepository productoRepository;

    public CategoriaRepository(JdbcTemplate jdbc, ProductoRepository productoRepository) {
        this.productoRepository = productoRepository;

        spInsertar = LlamadaBd.procedimiento(jdbc, "sp_insertar_categoria",
                new SqlParameter("p_nombre", Types.VARCHAR),
                new SqlParameter("p_descripcion", Types.VARCHAR),
                new SqlOutParameter("p_id_categoria", Types.NUMERIC));

        spObtener = LlamadaBd.procedimiento(jdbc, "sp_obtener_categoria",
                new SqlParameter("p_id_categoria", Types.NUMERIC),
                new SqlOutParameter("p_nombre", Types.VARCHAR),
                new SqlOutParameter("p_descripcion", Types.VARCHAR));

        spActualizar = LlamadaBd.procedimiento(jdbc, "sp_actualizar_categoria",
                new SqlParameter("p_id_categoria", Types.NUMERIC),
                new SqlParameter("p_nombre", Types.VARCHAR),
                new SqlParameter("p_descripcion", Types.VARCHAR));

        spEliminar = LlamadaBd.procedimiento(jdbc, "sp_eliminar_categoria",
                new SqlParameter("p_id_categoria", Types.NUMERIC));

        spListar = LlamadaBd.procedimiento(jdbc, "sp_listar_categorias",
                new SqlOutParameter("p_cursor", OracleTypes.CURSOR, MAPEO));
    }

    public Optional<Categoria> findById(Integer id) {
        Map<String, Object> salida = spObtener.execute(new MapSqlParameterSource("p_id_categoria", id));
        String nombre = (String) salida.get("p_nombre");
        if (nombre == null || NO_EXISTE.equals(nombre)) {
            return Optional.empty();
        }
        Categoria categoria = new Categoria();
        categoria.setId(id);
        categoria.setNombre(nombre);
        return Optional.of(categoria);
    }

    public List<Categoria> findAll() {
        return LlamadaBd.lista(spListar.execute(new MapSqlParameterSource()));
    }

    /** Categorias con su lista de productos (pkg_producto.sp_listar_productos_categoria). */
    public List<Categoria> findAllWithProductos() {
        List<Categoria> categorias = new ArrayList<>(findAll());
        for (Categoria categoria : categorias) {
            List<Producto> productos = productoRepository.findByCategoria(categoria.getId());
            productos.forEach(p -> p.setCategoria(categoria));
            categoria.setProductos(productos);
        }
        return categorias;
    }

    public Categoria save(Categoria categoria) {
        if (categoria.getId() == null) {
            Map<String, Object> salida = spInsertar.execute(new MapSqlParameterSource()
                    .addValue("p_nombre", categoria.getNombre())
                    .addValue("p_descripcion", null));
            categoria.setId(LlamadaBd.entero(salida.get("p_id_categoria")));
        } else {
            // la pantalla solo edita el nombre: se conserva la descripcion que ya tiene en la BD
            Map<String, Object> actual = spObtener.execute(
                    new MapSqlParameterSource("p_id_categoria", categoria.getId()));
            spActualizar.execute(new MapSqlParameterSource()
                    .addValue("p_id_categoria", categoria.getId())
                    .addValue("p_nombre", categoria.getNombre())
                    .addValue("p_descripcion", actual.get("p_descripcion")));
        }
        return categoria;
    }

    public void deleteById(Integer id) {
        spEliminar.execute(new MapSqlParameterSource("p_id_categoria", id));
    }
}
