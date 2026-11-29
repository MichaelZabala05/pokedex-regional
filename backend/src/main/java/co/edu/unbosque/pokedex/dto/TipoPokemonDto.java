package co.edu.unbosque.pokedex.dto;

/** Tipo de un Pokémon con su posición: 1 = principal, 2 = secundario (RQ-7, RQ-9). */
public record TipoPokemonDto(Short idTipo, String nombreTipo, Short posicionTipo) { }
