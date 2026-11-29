package co.edu.unbosque.pokedex.repository.fila;

/**
 * Consulta 3: un ataque de la ficha.
 * Proyección de Spring Data: cada getter corresponde a un ALIAS del SELECT
 * nativo (getNombreTipo() <- "AS nombreTipo"). Jackson la convierte a
 * JSON en snake_case (nombre_tipo), que es lo que espera Angular.
 */
public interface AtaqueDePokemonFila {
    Integer getIdAtaque();
    String getNombreAtaque();
    String getTipo();
    String getCategoria();
    Integer getPoder();
    Integer getPrecisionAtaque();
}
