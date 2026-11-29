package co.edu.unbosque.pokedex.dto;

/** Número de un Pokémon dentro de una Pokédex regional (RQ-20). */
public record NumeroRegionalDto(
        Short idRegion,
        String nombreRegion,
        Integer idPokedexRegional,
        String nombrePokedex,
        Integer numeroRegional) { }
