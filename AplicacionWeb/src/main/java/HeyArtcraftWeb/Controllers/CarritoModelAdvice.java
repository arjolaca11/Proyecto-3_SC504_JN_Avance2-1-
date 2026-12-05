package HeyArtcraftWeb.Controllers;

import HeyArtcraftWeb.Carrito.CarritoSesion;
import org.springframework.web.bind.annotation.ControllerAdvice;
import org.springframework.web.bind.annotation.ModelAttribute;

@ControllerAdvice
public class CarritoModelAdvice {

    private final CarritoSesion carritoSesion;

    public CarritoModelAdvice(CarritoSesion carritoSesion) {
        this.carritoSesion = carritoSesion;
    }

    @ModelAttribute("carritoCount")
    public int carritoCount() {
        return carritoSesion.getItems().size();
    }
}
