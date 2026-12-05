package HeyArtcraftWeb.Controllers;

import HeyArtcraftWeb.Carrito.CarritoItem;
import HeyArtcraftWeb.Carrito.CarritoSesion;
import HeyArtcraftWeb.Domain.Direccion;
import HeyArtcraftWeb.Domain.Opcion;
import HeyArtcraftWeb.Domain.Pedido;
import HeyArtcraftWeb.Domain.Usuario;
import HeyArtcraftWeb.Service.DireccionService;
import HeyArtcraftWeb.Domain.Producto;
import HeyArtcraftWeb.Service.PedidoService;
import HeyArtcraftWeb.Service.ProductoService;
import HeyArtcraftWeb.Service.UsuarioService;
import java.math.BigDecimal;
import java.util.List;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestParam;

@Controller
public class CarritoController {

    private final ProductoService productoService;
    private final PedidoService pedidoService;
    private final UsuarioService usuarioService;
    private final DireccionService direccionService;
    private final CarritoSesion carritoSesion;

    public CarritoController(ProductoService productoService, PedidoService pedidoService,
            UsuarioService usuarioService, DireccionService direccionService, CarritoSesion carritoSesion) {
        this.productoService = productoService;
        this.pedidoService = pedidoService;
        this.usuarioService = usuarioService;
        this.direccionService = direccionService;
        this.carritoSesion = carritoSesion;
    }

    @PostMapping("/carrito/agregar")
    public String agregarAlCarrito(@RequestParam Integer productoId,
                                    @RequestParam(required = false) String textoPersonalizado,
                                    @RequestParam Integer tamanoId,
                                    @RequestParam Integer materialId,
                                    @RequestParam(required = false) String especificaciones) {
        Producto producto = productoService.getProducto(productoId);
        if (producto == null) {
            return "redirect:/catalogo";
        }

        Opcion tamano = buscar(producto.getTamanos(), tamanoId);
        Opcion material = buscar(producto.getMateriales(), materialId);
        if (tamano == null || material == null) {
            return "redirect:/catalogo/" + productoId;
        }

        // el precio final (base + ajuste del tamano) lo calcula la BD
        BigDecimal precio = productoService.getPrecioFinal(productoId, tamanoId);

        CarritoItem item = new CarritoItem(
                producto.getId(),
                producto.getNombre(),
                producto.getImagen(),
                textoPersonalizado,
                tamano.getId(),
                tamano.getNombre(),
                material.getId(),
                material.getNombre(),
                especificaciones,
                precio);

        carritoSesion.agregar(item);
        return "redirect:/carrito";
    }

    @GetMapping("/carrito")
    public String verCarrito(Model model) {
        cargarResumen(model);
        return "carrito/ver";
    }

    @PostMapping("/carrito/eliminar/{indice}")
    public String eliminarDelCarrito(@PathVariable int indice) {
        carritoSesion.eliminar(indice);
        return "redirect:/carrito";
    }

    @PostMapping("/carrito/confirmar")
    public String confirmarCompra(@RequestParam Integer direccionId, Model model) {
        if (carritoSesion.estaVacio()) {
            return "redirect:/carrito";
        }

        Pedido pedido = pedidoService.confirmarCompra(carritoSesion, direccionId,
                usuarioService.getUsuarioAutenticado());

        cargarResumen(model);
        model.addAttribute("pedidoConfirmado", pedido);
        return "carrito/ver";
    }

    private void cargarResumen(Model model) {
        model.addAttribute("items", carritoSesion.getItems());
        model.addAttribute("subtotal", carritoSesion.calcularSubtotal());
        model.addAttribute("direcciones", direccionesDelUsuario());
    }

    /** El carrito es publico: si no hay sesion iniciada no hay direcciones que mostrar. */
    private List<Direccion> direccionesDelUsuario() {
        try {
            Usuario usuario = usuarioService.getUsuarioAutenticado();
            return direccionService.listarDelUsuario(usuario.getIdUsuario());
        } catch (IllegalStateException sinSesion) {
            return List.of();
        }
    }

    private Opcion buscar(List<Opcion> opciones, Integer id) {
        return opciones.stream().filter(o -> o.getId().equals(id)).findFirst().orElse(null);
    }
}
