package co.edu.unbosque.pokedex.entity;

import jakarta.persistence.*;

/**
 * Tabla: nombre_pokemon  (RQ-2)
 * Pokemon (1:N) NombrePokemon  y  Idioma (1:N) NombrePokemon.
 * UNIQUE(id_pokemon, id_idioma): un solo nombre por idioma.
 */
@Entity
@Table(name = "nombre_pokemon",
       uniqueConstraints = @UniqueConstraint(name = "uq_nombre_pokemon_idioma",
                                             columnNames = {"id_pokemon", "id_idioma"}))
public class NombrePokemon {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "id_nombre")
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "id_pokemon", nullable = false)
    private Pokemon pokemon;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "id_idioma", nullable = false)
    private Idioma idioma;

    @Column(name = "nombre", nullable = false, length = 40)
    private String nombre;

    /** RQ-3: lado inverso de la relación 1:1 (la FK está en significado_nombre). */
    @OneToOne(mappedBy = "nombrePokemon", fetch = FetchType.LAZY)
    private SignificadoNombre significado;

    protected NombrePokemon() { }

    public Long getId() { return id; }
    public Pokemon getPokemon() { return pokemon; }
    public Idioma getIdioma() { return idioma; }
    public String getNombre() { return nombre; }
    public SignificadoNombre getSignificado() { return significado; }
}
