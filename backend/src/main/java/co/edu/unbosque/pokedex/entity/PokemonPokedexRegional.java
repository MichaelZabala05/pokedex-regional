package co.edu.unbosque.pokedex.entity;

import jakarta.persistence.*;

/**
 * Tabla: pokemon_pokedex_regional  (RQ-20, RQ-21)
 * N:M entre Pokemon y PokedexRegional CON atributo propio: numero_regional.
 * El número regional depende de la pareja (pokemon, pokédex), no de uno
 * solo; por eso vive en la tabla puente (2FN) y se modela como entidad.
 * UNIQUE(id_pokedex_regional, numero_regional): no se repite un número
 * dentro de la misma Pokédex.
 */
@Entity
@Table(name = "pokemon_pokedex_regional",
       uniqueConstraints = @UniqueConstraint(name = "uq_pokedex_numero_regional",
                                             columnNames = {"id_pokedex_regional", "numero_regional"}))
public class PokemonPokedexRegional {

    @EmbeddedId
    private PokemonPokedexRegionalId id;

    @MapsId("idPokemon")
    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "id_pokemon")
    private Pokemon pokemon;

    @MapsId("idPokedexRegional")
    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "id_pokedex_regional")
    private PokedexRegional pokedexRegional;

    @Column(name = "numero_regional", nullable = false)
    private Integer numeroRegional;

    protected PokemonPokedexRegional() { }

    public PokemonPokedexRegionalId getId() { return id; }
    public Pokemon getPokemon() { return pokemon; }
    public PokedexRegional getPokedexRegional() { return pokedexRegional; }
    public Integer getNumeroRegional() { return numeroRegional; }
}
