package co.edu.unbosque.pokedex.entity;

import jakarta.persistence.Column;
import jakarta.persistence.Embeddable;

import java.io.Serializable;
import java.util.Objects;

/**
 * Clave primaria compuesta de pokemon_pokedex_regional:
 * (id_pokemon, id_pokedex_regional).
 */
@Embeddable
public class PokemonPokedexRegionalId implements Serializable {

    @Column(name = "id_pokemon")
    private Long idPokemon;

    @Column(name = "id_pokedex_regional")
    private Integer idPokedexRegional;

    protected PokemonPokedexRegionalId() { }

    public PokemonPokedexRegionalId(Long idPokemon, Integer idPokedexRegional) {
        this.idPokemon = idPokemon;
        this.idPokedexRegional = idPokedexRegional;
    }

    public Long getIdPokemon() { return idPokemon; }
    public Integer getIdPokedexRegional() { return idPokedexRegional; }

    @Override
    public boolean equals(Object o) {
        if (this == o) return true;
        if (!(o instanceof PokemonPokedexRegionalId otro)) return false;
        return Objects.equals(idPokemon, otro.idPokemon)
                && Objects.equals(idPokedexRegional, otro.idPokedexRegional);
    }

    @Override
    public int hashCode() {
        return Objects.hash(idPokemon, idPokedexRegional);
    }
}
