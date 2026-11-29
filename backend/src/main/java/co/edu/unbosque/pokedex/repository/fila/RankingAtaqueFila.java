package co.edu.unbosque.pokedex.repository.fila;

/**
 * Consulta 12: puesto de un ataque dentro de su tipo (RANK).
 * Proyección de Spring Data: cada getter corresponde a un ALIAS del SELECT
 * nativo (getNombreTipo() <- "AS nombreTipo"). Jackson la convierte a
 * JSON en snake_case (nombre_tipo), que es lo que espera Angular.
 */
public interface RankingAtaqueFila {
    String getNombreTipo();
    Long getPuesto();
    String getNombreAtaque();
    Integer getPoder();
}
