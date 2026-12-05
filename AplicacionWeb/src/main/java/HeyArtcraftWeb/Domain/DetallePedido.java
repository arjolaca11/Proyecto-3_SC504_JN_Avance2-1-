package HeyArtcraftWeb.Domain;

import java.math.BigDecimal;
import lombok.Data;
import lombok.EqualsAndHashCode;
import lombok.NoArgsConstructor;
import lombok.ToString;

@Data
@NoArgsConstructor
public class DetallePedido {

    private Integer id;

    @ToString.Exclude
    @EqualsAndHashCode.Exclude
    private Pedido pedido;

    private Producto producto;
    private String nombreProducto;
    private String textoPersonalizado;
    private String tamanoSeleccionado;
    private String materialSeleccionado;
    private String especificaciones;
    private Integer cantidad = 1;
    private BigDecimal precioUnitario;
}
 