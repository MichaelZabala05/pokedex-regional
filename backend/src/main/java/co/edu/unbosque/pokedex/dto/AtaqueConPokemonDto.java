package co.edu.unbosque.pokedex.dto;

import java.util.List;

/** Ataque y los Pokémon que lo aprenden (RQ-13). */
public record AtaqueConPokemonDto(Integer idAtaque, String nombreAtaque, List<PokemonResumenDto> pokemon) { }
