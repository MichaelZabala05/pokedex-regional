package co.edu.unbosque.pokedex.repository.fila;

/**
 * Consulta 9: cantidad, peso promedio y ataque más poderoso de un tipo.
 * Proyección de Spring Data: cada getter corresponde a un ALIAS del SELECT
 * nativo (getNombreTipo() <- "AS nombreTipo"). Jackson la convierte a
 * JSON en snake_case (nombre_tipo), que es lo que espera Angular.
 */
public interface ResumenTipoFila {
    String getNombreTipo();
    Long getCantidadPokemon();
    java.math.BigDecimal getPesoPromedioKg();
    Integer getPoderMaximo();
    String getAtaqueMasPoderoso();
}
