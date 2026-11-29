package co.edu.unbosque.pokedex.repository.fila;

/**
 * Consulta 6: Pokémon con más ataques que el promedio.
 * Proyección de Spring Data: cada getter corresponde a un ALIAS del SELECT
 * nativo (getNombreTipo() <- "AS nombreTipo"). Jackson la convierte a
 * JSON en snake_case (nombre_tipo), que es lo que espera Angular.
 */
public interface PokemonVersatilFila {
    Integer getNumeroNacional();
    String getNombreLatino();
    String getImagenNormal();
    Integer getAtaques();
}
