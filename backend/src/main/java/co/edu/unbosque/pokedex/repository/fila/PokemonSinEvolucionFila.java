package co.edu.unbosque.pokedex.repository.fila;

/**
 * Consulta 7: Pokémon que no evoluciona.
 * Proyección de Spring Data: cada getter corresponde a un ALIAS del SELECT
 * nativo (getNombreTipo() <- "AS nombreTipo"). Jackson la convierte a
 * JSON en snake_case (nombre_tipo), que es lo que espera Angular.
 */
public interface PokemonSinEvolucionFila {
    Integer getNumeroNacional();
    String getNombreLatino();
    String getTipoPrincipal();
    String getImagenNormal();
}
