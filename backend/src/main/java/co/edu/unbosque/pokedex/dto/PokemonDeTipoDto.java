package co.edu.unbosque.pokedex.dto;

/** Pokémon de un tipo, indicando si lo tiene como principal o secundario (RQ-8). */
public record PokemonDeTipoDto(
        Integer numeroNacional,
        String nombreLatino,
        String nombreJapones,
        Short posicionTipo,
        String rolTipo,
        String imagenNormal) { }
