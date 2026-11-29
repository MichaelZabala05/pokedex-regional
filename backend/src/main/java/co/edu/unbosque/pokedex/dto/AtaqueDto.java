package co.edu.unbosque.pokedex.dto;

/** Ataque con la cantidad de Pokémon que lo aprenden (RQ-10, RQ-13). Se construye en JPQL. */
public record AtaqueDto(Integer idAtaque, String nombreAtaque, Long cantidadPokemon) { }
