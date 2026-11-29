package co.edu.unbosque.pokedex.exception;

/** Se lanza cuando un recurso no existe; el manejador responde 404. */
public class NoEncontradoException extends RuntimeException {
    public NoEncontradoException(String mensaje) {
        super(mensaje);
    }
}
