package HeyArtcraftWeb.Service;

import HeyArtcraftWeb.Carrito.CarritoItem;
import HeyArtcraftWeb.Carrito.CarritoSesion;
import HeyArtcraftWeb.Domain.Pedido;
import HeyArtcraftWeb.Domain.Usuario;
import HeyArtcraftWeb.Repository.DireccionRepository;
import HeyArtcraftWeb.Repository.FacturaRepository;
import HeyArtcraftWeb.Repository.PedidoRepository;
import java.util.ArrayList;
import java.util.Comparator;
import java.util.List;
import java.util.Locale;
import java.util.NoSuchElementException;
import org.springframework.security.access.AccessDeniedException;
import org.springframework.stereotype.Service;

/**
 * Casos de uso de los pedidos. Las reglas (precio de cada linea, flujo de estados,
 * factura al pagar) las aplica la BD; aqui solo se orquestan las llamadas.
 */
@Service
public class PedidoService {

    /** Largo maximo del texto de una linea en la BD (fn_texto_valido). */
    private static final int MAX_TEXTO = 500;

    private static final List<String> ESTADOS_ACTIVOS = List.of(
            Pedido.ESTADO_PENDIENTE, Pedido.ESTADO_PAGADO,
            Pedido.ESTADO_EN_PREPARACION, Pedido.ESTADO_ENVIADO);

    private static final List<String> ESTADOS_HISTORIAL = List.of(
            Pedido.ESTADO_ENTREGADO, Pedido.ESTADO_CANCELADO);

    private final PedidoRepository pedidoRepository;

    private final DireccionRepository direccionRepository;
    private final FacturaRepository facturaRepository;

    public PedidoService(PedidoRepository pedidoRepository, DireccionRepository direccionRepository,
            FacturaRepository facturaRepository) {
        this.pedidoRepository = pedidoRepository;
        this.direccionRepository = direccionRepository;
        this.facturaRepository = facturaRepository;
    }

    /**
     * Crea el pedido, agrega sus lineas y lo paga (la BD genera la factura al pagar).
     * Si algo falla se elimina el pedido a medio crear.
     */
    public Pedido confirmarCompra(CarritoSesion carrito, Integer idDireccion, Usuario usuario) {
        Integer idPedido = pedidoRepository.insertar(usuario.getIdUsuario(), idDireccion);

        try {
            for (CarritoItem item : carrito.getItems()) {
                pedidoRepository.agregarDetalle(idPedido, item.getProductoId(), item.getTamanoId(),
                        item.getMaterialId(), 1, textoParaBd(item));
            }
            pedidoRepository.cambiarEstado(idPedido, pedidoRepository.idEstado(Pedido.ESTADO_PAGADO));
        } catch (RuntimeException e) {
            descartar(idPedido);
            throw e;
        }

        Pedido pedido = obtenerConDetalle(idPedido);
        pedido.setUsuario(usuario);
        carrito.vaciar();
        // Texto de la direccion y total con IVA: ambos vienen de la BD.
        direccionRepository.obtener(idDireccion).ifPresent(d -> pedido.setDireccion(
                d.getProvincia() + ", " + d.getCanton() + ", " + d.getDistrito()));
        facturaRepository.listarPorUsuario(usuario.getIdUsuario()).stream()
                .filter(f -> f.getIdPedido().equals(idPedido))
                .findFirst()
                .ifPresent(f -> pedido.setTotal(f.getMontoTotal()));
        return pedido;
    }

    public List<Pedido> getPedidosDeUsuario(Usuario usuario) {
        return pedidoRepository.listarPorUsuario(usuario.getIdUsuario());
    }

    public Pedido getPedidoDeUsuario(Integer idPedido, Usuario usuario) {
        Pedido pedido = obtenerConDetalle(idPedido);

        if (pedido.getUsuario() == null
                || !pedido.getUsuario().getIdUsuario().equals(usuario.getIdUsuario())) {
            throw new AccessDeniedException("El pedido " + idPedido + " no pertenece al usuario autenticado");
        }
        pedido.setUsuario(usuario);
        return pedido;
    }

    /** Pedidos que todavia requieren atencion del administrador, del mas antiguo al mas reciente. */
    public List<Pedido> getPedidosPendientes() {
        return listarPorEstados(ESTADOS_ACTIVOS);
    }

    /** Pasa el pedido al siguiente estado del flujo (Pendiente > Pagado > En preparacion > Enviado > Entregado). */
    public Pedido avanzarPedido(Integer idPedido) {
        Pedido pedido = obtener(idPedido);
        String siguiente = pedido.getSiguienteEstado();
        if (siguiente == null) {
            throw new IllegalStateException("El pedido " + idPedido + " ya no tiene un siguiente estado");
        }
        pedidoRepository.cambiarEstado(idPedido, pedidoRepository.idEstado(siguiente));
        return obtener(idPedido);
    }

    /** Cancela el pedido a nombre de su dueno (la BD solo lo permite en Pendiente o Pagado). */
    public Pedido cancelarPedido(Integer idPedido) {
        Pedido pedido = obtener(idPedido);
        pedidoRepository.cancelar(idPedido, pedido.getUsuario().getIdUsuario());
        return obtener(idPedido);
    }

    public List<Pedido> getHistorialPedidos() {
        return listarPorEstados(ESTADOS_HISTORIAL);
    }

    /** Busca en el historial por numero, cliente, correo o nombre de producto. */
    public List<Pedido> buscarEnHistorial(String texto) {
        if (texto == null || texto.isBlank()) {
            return getHistorialPedidos();
        }
        String buscado = texto.trim().toLowerCase(Locale.ROOT);
        return getHistorialPedidos().stream()
                .filter(p -> coincide(p, buscado))
                .toList();
    }

    private boolean coincide(Pedido pedido, String buscado) {
        if (String.valueOf(pedido.getId()).equals(buscado.replace("#", ""))) {
            return true;
        }
        Usuario cliente = pedido.getUsuario();
        if (cliente != null && (contiene(cliente.getNombre(), buscado) || contiene(cliente.getCorreo(), buscado))) {
            return true;
        }
        return pedido.getDetalles().stream().anyMatch(d -> contiene(d.getNombreProducto(), buscado));
    }

    private boolean contiene(String valor, String buscado) {
        return valor != null && valor.toLowerCase(Locale.ROOT).contains(buscado);
    }

    private List<Pedido> listarPorEstados(List<String> estados) {
        List<Pedido> pedidos = new ArrayList<>();
        for (String estado : estados) {
            pedidos.addAll(pedidoRepository.listarPorEstado(pedidoRepository.idEstado(estado)));
        }
        pedidos.sort(Comparator.comparing(Pedido::getFechaCreacion));
        pedidos.forEach(pedidoRepository::cargarDetalles);
        return pedidos;
    }

    private Pedido obtener(Integer idPedido) {
        return pedidoRepository.findById(idPedido)
                .orElseThrow(() -> new NoSuchElementException("Pedido no encontrado: " + idPedido));
    }

    private Pedido obtenerConDetalle(Integer idPedido) {
        return pedidoRepository.findByIdConDetalle(idPedido)
                .orElseThrow(() -> new NoSuchElementException("Pedido no encontrado: " + idPedido));
    }

    /** La BD solo guarda un texto por linea: se une el texto personalizado con las especificaciones. */
    private String textoParaBd(CarritoItem item) {
        StringBuilder texto = new StringBuilder();
        if (tieneValor(item.getTextoPersonalizado())) {
            texto.append(item.getTextoPersonalizado().trim());
        }
        if (tieneValor(item.getEspecificaciones())) {
            if (texto.length() > 0) {
                texto.append(" | ");
            }
            texto.append(item.getEspecificaciones().trim());
        }
        String limpio = texto.toString().replaceAll("[\\r\\n]+", " ");
        return limpio.isEmpty() ? null
                : limpio.substring(0, Math.min(limpio.length(), MAX_TEXTO));
    }

    private boolean tieneValor(String valor) {
        return valor != null && !valor.isBlank();
    }

    private void descartar(Integer idPedido) {
        try {
            pedidoRepository.eliminar(idPedido);
        } catch (RuntimeException ignorada) {
            // si tampoco se puede eliminar, queda Pendiente y se muestra el error original
        }
    }
}
