package co.edu.unbosque.pokedex.repository.fila;

/**
 * Consulta 5: cantidad de Pokémon de un tipo en una región.
 * Proyección de Spring Data: cada getter corresponde a un ALIAS del SELECT
 * nativo (getNombreTipo() <- "AS nombreTipo"). Jackson la convierte a
 * JSON en snake_case (nombre_tipo), que es lo que espera Angular.
 */
public interface TipoPorRegionFila {
    String getNombreRegion();
    String getNombreTipo();
    Long getCantidad();
}
