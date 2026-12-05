package HeyArtcraftWeb.Repository;

public class ModuloPendienteException extends RuntimeException {

    private final String modulo;

    public ModuloPendienteException(String modulo) {
        super("Módulo pendiente de entrega en la BD: " + modulo);
        this.modulo = modulo;
    }

    public String getModulo() {
        return modulo;
    }
}
