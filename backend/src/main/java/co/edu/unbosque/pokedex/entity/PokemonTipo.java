package co.edu.unbosque.pokedex.entity;

import jakarta.persistence.*;

/**
 * Tabla: pokemon_tipo  (RQ-7, RQ-8)
 * Resuelve la relación N:M entre Pokemon y Tipo.
 *
 * Se modela como ENTIDAD (y no con @ManyToMany) porque la relación tiene
 * un atributo propio: posicion_tipo (1 = principal, 2 = secundario).
 * Ese atributo depende de la pareja (pokemon, tipo) completa -> 2FN.
 *
 * @EmbeddedId  = la PK compuesta (id_pokemon, id_tipo)
 * @MapsId      = indica que cada parte de la PK es también una FK
 */
@Entity
@Table(name = "pokemon_tipo",
       uniqueConstraints = @UniqueConstraint(name = "uq_pokemon_tipo_posicion",
                                             columnNames = {"id_pokemon", "posicion_tipo"}))
public class PokemonTipo {

    @EmbeddedId
    private PokemonTipoId id;

    @MapsId("idPokemon")
    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "id_pokemon")
    private Pokemon pokemon;

    @MapsId("idTipo")
    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "id_tipo")
    private Tipo tipo;

    /** 1 o 2 (CHECK en la base de datos). */
    @Column(name = "posicion_tipo", nullable = false)
    private Short posicion;

    protected PokemonTipo() { }

    public PokemonTipoId getId() { return id; }
    public Pokemon getPokemon() { return pokemon; }
    public Tipo getTipo() { return tipo; }
    public Short getPosicion() { return posicion; }
}
