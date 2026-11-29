package co.edu.unbosque.pokedex.dto;

/** Subregión con la cantidad de Pokémon que la habitan (RQ-18). Se construye en JPQL. */
public record SubregionDto(Integer idSubregion, Short idRegion, String nombreSubregion, Long cantidad) { }
