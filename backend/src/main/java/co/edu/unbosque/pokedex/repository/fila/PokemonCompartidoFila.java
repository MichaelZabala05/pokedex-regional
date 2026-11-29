package co.edu.unbosque.pokedex.repository.fila;

/**
 * Consulta 10: Pokémon presente en las dos regiones (INTERSECT).
 * Proyección de Spring Data: cada getter corresponde a un ALIAS del SELECT
 * nativo (getNombreTipo() <- "AS nombreTipo"). Jackson la convierte a
 * JSON en snake_case (nombre_tipo), que es lo que espera Angular.
 */
public interface PokemonCompartidoFila {
    Integer getNumeroNacional();
    String getNombreLatino();
    String getImagenNormal();
}
