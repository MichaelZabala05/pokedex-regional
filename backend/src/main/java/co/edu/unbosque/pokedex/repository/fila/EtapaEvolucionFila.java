package co.edu.unbosque.pokedex.repository.fila;

/**
 * Consulta 11: una etapa de la cadena evolutiva (CTE recursiva).
 * Proyección de Spring Data: cada getter corresponde a un ALIAS del SELECT
 * nativo (getNombreTipo() <- "AS nombreTipo"). Jackson la convierte a
 * JSON en snake_case (nombre_tipo), que es lo que espera Angular.
 */
public interface EtapaEvolucionFila {
    Integer getEtapa();
    Integer getNumeroNacional();
    String getNombreLatino();
    String getImagenNormal();
    Integer getEvolucionaDe();
    String getMetodo();
    Integer getNivelMinimo();
}
