package co.edu.unbosque.pokedex.entity;

import jakarta.persistence.*;

import java.util.ArrayList;
import java.util.List;

/**
 * Tabla: pokedex_regional  (RQ-19)
 * Region (1:N) PokedexRegional: una región puede tener varias Pokédex
 * (por ejemplo Johto Original y Johto Actualizada).
 */
@Entity
@Table(name = "pokedex_regional")
public class PokedexRegional {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "id_pokedex_regional")
    private Integer id;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "id_region", nullable = false)
    private Region region;

    @Column(name = "nombre_pokedex", nullable = false, unique = true, length = 60)
    private String nombre;

    @OneToMany(mappedBy = "pokedexRegional")
    private List<PokemonPokedexRegional> registros = new ArrayList<>();

    protected PokedexRegional() { }

    public Integer getId() { return id; }
    public Region getRegion() { return region; }
    public String getNombre() { return nombre; }
    public List<PokemonPokedexRegional> getRegistros() { return registros; }
}
