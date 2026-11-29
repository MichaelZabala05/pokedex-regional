package co.edu.unbosque.pokedex.exception;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.http.HttpStatus;
import org.springframework.http.HttpStatusCode;
import org.springframework.http.ResponseEntity;
import org.springframework.http.converter.HttpMessageNotReadableException;
import org.springframework.web.ErrorResponse;
import org.springframework.web.bind.MethodArgumentNotValidException;
import org.springframework.web.bind.MissingServletRequestParameterException;
import org.springframework.web.bind.annotation.ExceptionHandler;
import org.springframework.web.bind.annotation.RestControllerAdvice;
import org.springframework.web.method.annotation.MethodArgumentTypeMismatchException;

import java.sql.SQLException;
import java.util.Map;

/**
 * Manejador central de errores: convierte cualquier excepción en un JSON
 * { "error": "mensaje" } con el código HTTP adecuado. Angular muestra ese
 * mensaje al usuario.
 *
 * Los errores de MySQL se traducen sin filtrar detalles internos
 * (nombres de tablas o consultas):
 *   SQLSTATE 45000 -> mensajes lanzados con SIGNAL en triggers y procedimientos
 *   1062           -> valor UNIQUE repetido
 *   3819           -> CHECK no cumplido
 *   1452           -> clave foránea inexistente
 */
@RestControllerAdvice
public class ManejadorErrores {

    private static final Logger log = LoggerFactory.getLogger(ManejadorErrores.class);

    @ExceptionHandler(NoEncontradoException.class)
    public ResponseEntity<Map<String, String>> noEncontrado(NoEncontradoException ex) {
        return respuesta(HttpStatus.NOT_FOUND, ex.getMessage());
    }

    @ExceptionHandler(SolicitudInvalidaException.class)
    public ResponseEntity<Map<String, String>> invalida(SolicitudInvalidaException ex) {
        return respuesta(HttpStatus.BAD_REQUEST, ex.getMessage());
    }

    /** Falla alguna validación de @Valid (@NotBlank, @Min, ...): se devuelve el primer mensaje. */
    @ExceptionHandler(MethodArgumentNotValidException.class)
    public ResponseEntity<Map<String, String>> validacion(MethodArgumentNotValidException ex) {
        String mensaje = ex.getBindingResult().getFieldErrors().stream()
                .findFirst()
                .map(e -> e.getDefaultMessage())
                .orElse("Datos inválidos.");
        return respuesta(HttpStatus.BAD_REQUEST, mensaje);
    }

    /** Parámetros con formato incorrecto (p. ej. /api/pokemon/abc) o JSON mal formado. */
    @ExceptionHandler({MethodArgumentTypeMismatchException.class,
                       MissingServletRequestParameterException.class,
                       HttpMessageNotReadableException.class})
    public ResponseEntity<Map<String, String>> parametros(Exception ex) {
        return respuesta(HttpStatus.BAD_REQUEST, "Parámetros inválidos en la petición.");
    }

    /** Todo lo demás: errores de MySQL o de Spring (ruta inexistente, método no permitido...). */
    @ExceptionHandler(Exception.class)
    public ResponseEntity<Map<String, String>> general(Exception ex) {
        SQLException sql = buscarSqlException(ex);
        if (sql != null) {
            if ("45000".equals(sql.getSQLState())) {
                return respuesta(HttpStatus.BAD_REQUEST, sql.getMessage());
            }
            switch (sql.getErrorCode()) {
                case 1062 -> { return respuesta(HttpStatus.CONFLICT, "Ya existe un registro con esos datos (valor único repetido)."); }
                case 3819 -> { return respuesta(HttpStatus.BAD_REQUEST, "Un valor no cumple las reglas de la base de datos."); }
                case 1452 -> { return respuesta(HttpStatus.BAD_REQUEST, "Se hace referencia a un registro que no existe."); }
                default -> { /* sigue abajo como error 500 */ }
            }
        }
        if (ex instanceof ErrorResponse errorSpring) {
            HttpStatusCode estado = errorSpring.getStatusCode();
            String mensaje = estado.value() == 404 ? "Recurso no encontrado." : "Petición no válida.";
            return ResponseEntity.status(estado).body(Map.of("error", mensaje));
        }
        log.error("Error no controlado", ex);
        return respuesta(HttpStatus.INTERNAL_SERVER_ERROR, "Error interno del servidor.");
    }

    /** Recorre la cadena de causas (Spring -> Hibernate -> JDBC) hasta encontrar la SQLException. */
    private static SQLException buscarSqlException(Throwable t) {
        while (t != null) {
            if (t instanceof SQLException s) {
                return s;
            }
            t = t.getCause();
        }
        return null;
    }

    private static ResponseEntity<Map<String, String>> respuesta(HttpStatus estado, String mensaje) {
        return ResponseEntity.status(estado).body(Map.of("error", mensaje == null ? "" : mensaje));
    }
}
