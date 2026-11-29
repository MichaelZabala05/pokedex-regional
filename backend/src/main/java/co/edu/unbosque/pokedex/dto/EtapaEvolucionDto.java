package co.edu.unbosque.pokedex.dto;

/**
 * Una etapa de la cadena evolutiva (resultado de la CTE recursiva, consulta 11).
 * evolucionaDe = número nacional de la preevolución (null en la forma base).
 */
public record EtapaEvolucionDto(
        Integer etapa,
        Integer numeroNacional,
        String nombreLatino,
        String imagenNormal,
        Integer evolucionaDe,
        String metodo,
        Integer nivelMinimo) { }
