package co.edu.unbosque.pokedex.entity;

import jakarta.persistence.Column;
import jakarta.persistence.Embeddable;

import java.io.Serializable;
import java.util.Objects;

/**
 * Clave primaria compuesta de pokemon_tipo: (id_pokemon, id_tipo).
 * JPA exige que una clave compuesta sea Serializable e implemente
 * equals() y hashCode() comparando TODOS sus campos.
 */
@Embeddable
public class PokemonTipoId implements Serializable {

    @Column(name = "id_pokemon")
    private Long idPokemon;

    @Column(name = "id_tipo")
    private Short idTipo;

    protected PokemonTipoId() { }

    public PokemonTipoId(Long idPokemon, Short idTipo) {
        this.idPokemon = idPokemon;
        this.idTipo = idTipo;
    }

    public Long getIdPokemon() { return idPokemon; }
    public Short getIdTipo() { return idTipo; }

    @Override
    public boolean equals(Object o) {
        if (this == o) return true;
        if (!(o instanceof PokemonTipoId otro)) return false;
        return Objects.equals(idPokemon, otro.idPokemon) && Objects.equals(idTipo, otro.idTipo);
    }

    @Override
    public int hashCode() {
        return Objects.hash(idPokemon, idTipo);
    }
}
