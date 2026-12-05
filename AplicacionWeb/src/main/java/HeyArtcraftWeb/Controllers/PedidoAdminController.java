package HeyArtcraftWeb.Controllers;

import HeyArtcraftWeb.Service.PedidoService;
import org.springframework.context.MessageSource;
import org.springframework.dao.DataAccessException;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import java.util.Locale;
import java.util.NoSuchElementException;

@Controller
@RequestMapping("/pedidos/admin")
public class PedidoAdminController {

    private final PedidoService pedidoService;
    private final MessageSource messageSource;

    public PedidoAdminController(PedidoService pedidoService, MessageSource messageSource) {
        this.pedidoService = pedidoService;
        this.messageSource = messageSource;
    }

    @GetMapping({"", "/"})
    public String pendientes(Model model) {
        model.addAttribute("pedidos", pedidoService.getPedidosPendientes());
        return "pedidosAdmin/pendientes";
    }

    @PostMapping("/{id}/completar")
    public String completar(@PathVariable Integer id, RedirectAttributes redirectAttributes) {
        try {
            pedidoService.avanzarPedido(id);
            redirectAttributes.addFlashAttribute("todoOk", traducir("pedido.admin.avanzado.ok"));
        } catch (NoSuchElementException e) {
            redirectAttributes.addFlashAttribute("error", traducir("pedido.admin.error.noEncontrado"));
        } catch (IllegalStateException | DataAccessException e) {
            redirectAttributes.addFlashAttribute("error", traducir("pedido.admin.error.estado"));
        }
        return "redirect:/pedidos/admin";
    }

    @PostMapping("/{id}/cancelar")
    public String cancelar(@PathVariable Integer id, RedirectAttributes redirectAttributes) {
        try {
            pedidoService.cancelarPedido(id);
            redirectAttributes.addFlashAttribute("todoOk", traducir("pedido.admin.cancelado.ok"));
        } catch (NoSuchElementException e) {
            redirectAttributes.addFlashAttribute("error", traducir("pedido.admin.error.noEncontrado"));
        } catch (DataAccessException e) {
            redirectAttributes.addFlashAttribute("error", traducir("pedido.admin.error.estado"));
        }
        return "redirect:/pedidos/admin";
    }

    @GetMapping("/historial")
    public String historial(@RequestParam(required = false) String q, Model model) {
        model.addAttribute("pedidos", pedidoService.buscarEnHistorial(q));
        model.addAttribute("q", q);
        return "pedidosAdmin/historial";
    }

    private String traducir(String clave) {
        return messageSource.getMessage(clave, null, clave, Locale.getDefault());
    }
}
