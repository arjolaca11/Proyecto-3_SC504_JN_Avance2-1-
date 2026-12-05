package HeyArtcraftWeb.Domain;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

@Data
@NoArgsConstructor
@AllArgsConstructor
public class UsuarioRol {

    private Integer idUsuario;
    private String nombre;
    private Integer idRol;
    private String nombreRol;
}
