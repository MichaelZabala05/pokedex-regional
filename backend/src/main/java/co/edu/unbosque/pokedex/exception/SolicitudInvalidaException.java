package co.edu.unbosque.pokedex.exception;

/** Se lanza cuando los datos de la petición no son válidos; el manejador responde 400. */
public class SolicitudInvalidaException extends RuntimeException {
    public SolicitudInvalidaException(String mensaje) {
        super(mensaje);
    }
}
