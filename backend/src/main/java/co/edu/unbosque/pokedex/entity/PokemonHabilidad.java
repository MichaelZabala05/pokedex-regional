package co.edu.unbosque.pokedex.entity;

import jakarta.persistence.*;

/**
 * Tabla: pokemon_habilidad (N:M Pokemon-Habilidad).
 * Es ENTIDAD (no @ManyToMany) porque tiene un atributo propio: es_oculta,
 * que depende de la pareja (Pokémon, habilidad) -> 2FN.
 */
@Entity
@Table(name = "pokemon_habilidad")
public class PokemonHabilidad {

    @EmbeddedId
    private PokemonHabilidadId id;

    @MapsId("idPokemon")
    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "id_pokemon")
    private Pokemon pokemon;

    @MapsId("idHabilidad")
    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "id_habilidad")
    private Habilidad habilidad;

    /** DEFAULT FALSE en la base de datos. */
    @Column(name = "es_oculta", nullable = false)
    private Boolean esOculta;

    protected PokemonHabilidad() { }

    public PokemonHabilidadId getId() { return id; }
    public Pokemon getPokemon() { return pokemon; }
    public Habilidad getHabilidad() { return habilidad; }
    public Boolean getEsOculta() { return esOculta; }
}
