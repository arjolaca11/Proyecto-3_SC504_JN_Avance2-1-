package HeyArtcraftWeb.Carrito;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.io.Serializable;
import java.math.BigDecimal;

@Data
@NoArgsConstructor
@AllArgsConstructor
public class CarritoItem implements Serializable {

    private Integer productoId;
    private String nombreProducto;
    private String imagenProducto;
    private String textoPersonalizado;
    private Integer tamanoId;
    private String tamanoSeleccionado;
    private Integer materialId;
    private String materialSeleccionado;
    private String especificaciones;
    private BigDecimal precioUnitario;
}
