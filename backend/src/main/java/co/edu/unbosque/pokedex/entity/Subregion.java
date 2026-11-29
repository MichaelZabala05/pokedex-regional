package co.edu.unbosque.pokedex.entity;

import jakarta.persistence.*;

import java.util.HashSet;
import java.util.Set;

/**
 * Tabla: subregion  (RQ-18, RQ-22)
 * Region (1:N) Subregion. UNIQUE(id_region, nombre_subregion).
 * No guarda datos de la región: se obtienen por la FK (3FN).
 */
@Entity
@Table(name = "subregion",
       uniqueConstraints = @UniqueConstraint(name = "uq_subregion_region_nombre",
                                             columnNames = {"id_region", "nombre_subregion"}))
public class Subregion {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "id_subregion")
    private Integer id;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "id_region", nullable = false)
    private Region region;

    @Column(name = "nombre_subregion", nullable = false, length = 40)
    private String nombre;

    /** Lado inverso de la N:M; el dueño es Pokemon.subregiones. */
    @ManyToMany(mappedBy = "subregiones")
    private Set<Pokemon> pokemon = new HashSet<>();

    protected Subregion() { }

    public Integer getId() { return id; }
    public Region getRegion() { return region; }
    public String getNombre() { return nombre; }
    public Set<Pokemon> getPokemon() { return pokemon; }
}
