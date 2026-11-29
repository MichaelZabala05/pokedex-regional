package co.edu.unbosque.pokedex.dto;

/** Nombre de un Pokémon en un idioma, con su significado (RQ-2, RQ-3). */
public record NombreIdiomaDto(
        String codigoIdioma,
        String nombreIdioma,
        String nombre,
        String significado,
        String origenEtimologico) { }
