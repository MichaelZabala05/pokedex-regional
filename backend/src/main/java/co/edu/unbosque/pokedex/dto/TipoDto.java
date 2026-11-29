package co.edu.unbosque.pokedex.dto;

/** Tipo con la cantidad de Pokémon que lo tienen (RQ-6). Se construye en la consulta JPQL. */
public record TipoDto(Short idTipo, String nombreTipo, Long cantidad) { }
