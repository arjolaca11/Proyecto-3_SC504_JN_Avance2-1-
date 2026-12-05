package HeyArtcraftWeb.Domain;

import java.io.Serializable;
import java.math.BigDecimal;
import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

/** Tamano o material que un producto ofrece (id de la BD, nombre y ajuste de precio). */
@Data
@NoArgsConstructor
@AllArgsConstructor
public class Opcion implements Serializable {

    private static final long serialVersionUID = 1L;

    private Integer id;
    private String nombre;
    private BigDecimal ajuste = BigDecimal.ZERO;
}
