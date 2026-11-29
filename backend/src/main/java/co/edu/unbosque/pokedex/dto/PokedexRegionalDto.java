package co.edu.unbosque.pokedex.dto;

/** Pokédex regional con la cantidad de Pokémon registrados (RQ-19). Se construye en JPQL. */
public record PokedexRegionalDto(Integer idPokedexRegional, Short idRegion, String nombrePokedex, Long cantidad) { }
