package co.edu.unbosque.pokedex.dto;

import co.edu.unbosque.pokedex.entity.VwPokemonResumen;
import com.fasterxml.jackson.annotation.JsonInclude;

/**
 * Pokémon dentro de una Pokédex regional (RQ-21) o de una subregión (RQ-22).
 * NON_NULL: los campos que no aplican (p. ej. numero_regional en una
 * subregión) no se envían, y así Angular no muestra la etiqueta regional.
 */
@JsonInclude(JsonInclude.Include.NON_NULL)
public record PokemonDeListaDto(
        String nombreRegion,
        String nombrePokedex,
        Integer numeroRegional,
        String nombreSubregion,
        String regionPrincipal,
        Integer numeroNacional,
        String nombreLatino,
        String tipoPrincipal,
        String tipoSecundario,
        String imagenNormal) {

    public static PokemonDeListaDto dePokedex(String region, String pokedex, Integer numeroRegional, VwPokemonResumen r) {
        return new PokemonDeListaDto(region, pokedex, numeroRegional, null, null, r.getNumeroNacional(),
                r.getNombreLatino(), r.getTipoPrincipal(), r.getTipoSecundario(), r.getImagenNormal());
    }

    public static PokemonDeListaDto deSubregion(String subregion, String region, VwPokemonResumen r) {
        return new PokemonDeListaDto(null, null, null, subregion, region, r.getNumeroNacional(),
                r.getNombreLatino(), r.getTipoPrincipal(), r.getTipoSecundario(), r.getImagenNormal());
    }
}
