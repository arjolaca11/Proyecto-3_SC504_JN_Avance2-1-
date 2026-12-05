package HeyArtcraftWeb.Domain;

import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.List;
import lombok.Data;

@Data
public class Producto {

    private Integer id;
    private String nombre;
    private BigDecimal precio;
    private String imagen;
    private String descripcion;
    private String tamanosDisponibles;
    private boolean personalizable = true;
    private boolean destacado = false;
    private Categoria categoria;

    /** Tamanos y materiales permitidos del producto (vienen de producto_tamano / producto_material). */
    private List<Opcion> tamanos = new ArrayList<>();
    private List<Opcion> materiales = new ArrayList<>();
}
