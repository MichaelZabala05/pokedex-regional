package co.edu.unbosque.pokedex.entity;

import jakarta.persistence.Column;
import jakarta.persistence.Embeddable;

import java.io.Serializable;
import java.util.Objects;

/** Clave primaria compuesta de pokemon_habilidad: (id_pokemon, id_habilidad). */
@Embeddable
public class PokemonHabilidadId implements Serializable {

    @Column(name = "id_pokemon")
    private Long idPokemon;

    @Column(name = "id_habilidad")
    private Integer idHabilidad;

    protected PokemonHabilidadId() { }

    public PokemonHabilidadId(Long idPokemon, Integer idHabilidad) {
        this.idPokemon = idPokemon;
        this.idHabilidad = idHabilidad;
    }

    public Long getIdPokemon() { return idPokemon; }
    public Integer getIdHabilidad() { return idHabilidad; }

    @Override
    public boolean equals(Object o) {
        if (this == o) return true;
        if (!(o instanceof PokemonHabilidadId otro)) return false;
        return Objects.equals(idPokemon, otro.idPokemon) && Objects.equals(idHabilidad, otro.idHabilidad);
    }

    @Override
    public int hashCode() {
        return Objects.hash(idPokemon, idHabilidad);
    }
}
