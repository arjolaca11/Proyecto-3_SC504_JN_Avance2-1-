package HeyArtcraftWeb.Domain;

import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;
import lombok.Data;
import lombok.NoArgsConstructor;
import lombok.ToString;

@Data
@NoArgsConstructor
public class Usuario {

    private Integer idUsuario;

    @NotBlank
    @Size(max = 100)
    private String nombre;

    @NotBlank
    @Email
    @Size(max = 150)
    private String correo;

    @ToString.Exclude
    @Size(min = 6)
    private String password;

    private LocalDateTime fechaRegistro;

    private List<Rol> roles = new ArrayList<>();
}
