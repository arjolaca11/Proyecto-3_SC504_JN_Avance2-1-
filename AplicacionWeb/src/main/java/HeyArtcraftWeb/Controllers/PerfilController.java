package HeyArtcraftWeb.Controllers;

import HeyArtcraftWeb.Domain.Pedido;
import HeyArtcraftWeb.Domain.Usuario;
import HeyArtcraftWeb.Service.FacturaPdfService;
import HeyArtcraftWeb.Service.FacturaService;
import HeyArtcraftWeb.Service.PedidoService;
import HeyArtcraftWeb.Service.UsuarioService;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.validation.Valid;
import org.springframework.context.MessageSource;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.Authentication;
import org.springframework.security.web.authentication.logout.SecurityContextLogoutHandler;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.validation.BindingResult;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.ModelAttribute;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import java.util.Locale;

@Controller
@RequestMapping("/perfil")
public class PerfilController {

    private final UsuarioService usuarioService;
    private final PedidoService pedidoService;
    private final FacturaPdfService facturaPdfService;
    private final FacturaService facturaService;
    private final MessageSource messageSource;

    public PerfilController(UsuarioService usuarioService, PedidoService pedidoService,
            FacturaPdfService facturaPdfService, FacturaService facturaService,
            MessageSource messageSource) {
        this.facturaService = facturaService;
        this.usuarioService = usuarioService;
        this.pedidoService = pedidoService;
        this.facturaPdfService = facturaPdfService;
        this.messageSource = messageSource;
    }

    @GetMapping({"", "/"})
    public String perfil(Model model) {
        model.addAttribute("usuario", usuarioService.getUsuarioAutenticado());
        return "perfil/perfil";
    }

    @GetMapping("/editar")
    public String formEditar(Model model) {
        model.addAttribute("usuario", usuarioService.getUsuarioAutenticado());
        return "perfil/editar";
    }

    @PostMapping("/editar")
    public String editar(@Valid @ModelAttribute("usuario") Usuario datos,
            BindingResult resultado,
            RedirectAttributes redirectAttributes,
            HttpServletRequest request,
            HttpServletResponse response,
            Authentication autenticacion) {

        if (resultado.hasErrors()) {
            return "perfil/editar";
        }

        boolean cambioCorreo;
        try {
            cambioCorreo = usuarioService.actualizarDatos(
                    usuarioService.getUsuarioAutenticado(), datos.getNombre(), datos.getCorreo());
        } catch (IllegalArgumentException e) {
            resultado.reject(e.getMessage());
            return "perfil/editar";
        }

        if (cambioCorreo) {
            new SecurityContextLogoutHandler().logout(request, response, autenticacion);
            return "redirect:/login?correoActualizado";
        }

        redirectAttributes.addFlashAttribute("todoOk", traducir("perfil.editar.ok"));
        return "redirect:/perfil";
    }

    @GetMapping("/password")
    public String formPassword() {
        return "perfil/password";
    }

    @PostMapping("/password")
    public String cambiarPassword(@RequestParam String passwordActual,
            @RequestParam String passwordNueva,
            @RequestParam String passwordConfirmacion,
            RedirectAttributes redirectAttributes) {

        Usuario usuario = usuarioService.getUsuarioAutenticado();
        try {
            usuarioService.cambiarPassword(usuario.getCorreo(),
                    passwordActual, passwordNueva, passwordConfirmacion);

            redirectAttributes.addFlashAttribute("todoOk", traducir("perfil.password.ok"));
            return "redirect:/perfil";

        } catch (IllegalArgumentException e) {
            redirectAttributes.addFlashAttribute("error", traducir(e.getMessage()));
            return "redirect:/perfil/password";
        }
    }

    @GetMapping("/facturas")
    public String facturas(Model model) {
        model.addAttribute("facturas",
                facturaService.listarDelUsuario(usuarioService.getIdUsuarioAutenticado()));
        return "perfil/facturas";
    }

    @GetMapping("/pedidos")
    public String historial(Model model) {
        Usuario usuario = usuarioService.getUsuarioAutenticado();
        model.addAttribute("pedidos", pedidoService.getPedidosDeUsuario(usuario));
        return "perfil/pedidos";
    }

    @GetMapping("/pedidos/{id}/factura")
    public ResponseEntity<byte[]> descargarFactura(@PathVariable Integer id) {
        Usuario usuario = usuarioService.getUsuarioAutenticado();
        Pedido pedido = pedidoService.getPedidoDeUsuario(id, usuario);
        byte[] pdf = facturaPdfService.generarFactura(pedido);

        return ResponseEntity.ok()
                .contentType(MediaType.APPLICATION_PDF)
                .header(HttpHeaders.CONTENT_DISPOSITION,
                        "attachment; filename=\"factura-" + pedido.getId() + ".pdf\"")
                .body(pdf);
    }

    private String traducir(String clave) {
        return messageSource.getMessage(clave, null, clave, Locale.getDefault());
    }
}
