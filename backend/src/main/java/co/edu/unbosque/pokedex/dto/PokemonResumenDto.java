package co.edu.unbosque.pokedex.dto;

import co.edu.unbosque.pokedex.entity.VwPokemonResumen;

/** Resumen de un Pokémon (una fila de la vista vw_pokemon_resumen). Se usa en listados. */
public record PokemonResumenDto(
        Long idPokemon,
        Integer numeroNacional,
        String nombreLatino,
        String nombreJapones,
        String nombreRomaji,
        String tipoPrincipal,
        String tipoSecundario,
        String nombreGenero,
        String imagenNormal) {

    public static PokemonResumenDto de(VwPokemonResumen r) {
        return new PokemonResumenDto(r.getIdPokemon(), r.getNumeroNacional(), r.getNombreLatino(),
                r.getNombreJapones(), r.getNombreRomaji(), r.getTipoPrincipal(),
                r.getTipoSecundario(), r.getNombreGenero(), r.getImagenNormal());
    }
}
