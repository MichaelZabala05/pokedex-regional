package co.edu.unbosque.pokedex.dto;

import java.util.List;

/** Variante Normal o Shiny con sus imágenes (RQ-14, RQ-15, RQ-16). */
public record VarianteDto(Long idVariante, String tipoColor, Boolean disponible, List<ImagenDto> imagenes) { }
