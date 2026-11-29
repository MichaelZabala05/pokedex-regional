package co.edu.unbosque.pokedex.entity;

import jakarta.persistence.*;

/**
 * Tabla: evolucion (relación recursiva Pokémon -> Pokémon).
 * Dos @ManyToOne hacia la MISMA entidad Pokemon: la preevolución (base)
 * y la evolución. UNIQUE(id_pokemon_evolucion): una sola preevolución.
 */
@Entity
@Table(name = "evolucion")
public class Evolucion {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "id_evolucion")
    private Integer id;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "id_pokemon_base", nullable = false)
    private Pokemon base;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "id_pokemon_evolucion", nullable = false, unique = true)
    private Pokemon evolucion;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "id_metodo", nullable = false)
    private MetodoEvolucion metodo;

    /** NULL cuando el método no depende del nivel. */
    @Column(name = "nivel_minimo")
    private Short nivelMinimo;

    protected Evolucion() { }

    public Integer getId() { return id; }
    public Pokemon getBase() { return base; }
    public Pokemon getEvolucion() { return evolucion; }
    public MetodoEvolucion getMetodo() { return metodo; }
    public Short getNivelMinimo() { return nivelMinimo; }
}
