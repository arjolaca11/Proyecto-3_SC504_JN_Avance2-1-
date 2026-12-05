package HeyArtcraftWeb.Domain;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;
import lombok.Data;
import lombok.EqualsAndHashCode;
import lombok.NoArgsConstructor;
import lombok.ToString;

@Data
@NoArgsConstructor
public class Pedido {

    /** Estados que existen en la tabla estado_pedido (el flujo lo valida pkg_funciones_compra). */
    public static final String ESTADO_PENDIENTE = "Pendiente";
    public static final String ESTADO_PAGADO = "Pagado";
    public static final String ESTADO_EN_PREPARACION = "En preparacion";
    public static final String ESTADO_ENVIADO = "Enviado";
    public static final String ESTADO_ENTREGADO = "Entregado";
    public static final String ESTADO_CANCELADO = "Cancelado";

    private Integer id;

    @ToString.Exclude
    @EqualsAndHashCode.Exclude
    private Usuario usuario;

    private LocalDateTime fechaCreacion = LocalDateTime.now();
    private LocalDateTime fechaEntrega;
    private BigDecimal subtotal;
    private Integer idDireccion;
    private String direccion;
    private BigDecimal total;
    private String estado = ESTADO_PENDIENTE;

    @ToString.Exclude
    @EqualsAndHashCode.Exclude
    private List<DetallePedido> detalles = new ArrayList<>();

    /** Siguiente estado del flujo normal, o null si el pedido ya termino o fue cancelado. */
    public String getSiguienteEstado() {
        if (ESTADO_PENDIENTE.equals(estado)) {
            return ESTADO_PAGADO;
        }
        if (ESTADO_PAGADO.equals(estado)) {
            return ESTADO_EN_PREPARACION;
        }
        if (ESTADO_EN_PREPARACION.equals(estado)) {
            return ESTADO_ENVIADO;
        }
        if (ESTADO_ENVIADO.equals(estado)) {
            return ESTADO_ENTREGADO;
        }
        return null;
    }

    public void agregarDetalle(DetallePedido detalle) {
        detalle.setPedido(this);
        this.detalles.add(detalle);
    }
}
