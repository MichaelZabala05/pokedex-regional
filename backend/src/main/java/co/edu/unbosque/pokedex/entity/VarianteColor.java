package co.edu.unbosque.pokedex.entity;

import jakarta.persistence.*;

import java.util.ArrayList;
import java.util.List;

/**
 * Tabla: variante_color  (RQ-14, RQ-15)
 * Pokemon (1:N) VarianteColor, máximo 2 filas: 'Normal' y 'Shiny'
 * (CHECK + UNIQUE(id_pokemon, tipo_color) en la base de datos).
 * Las variantes las crea el trigger trg_pokemon_ai_variantes.
 */
@Entity
@Table(name = "variante_color",
       uniqueConstraints = @UniqueConstraint(name = "uq_variante_pokemon_color",
                                             columnNames = {"id_pokemon", "tipo_color"}))
public class VarianteColor {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "id_variante")
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "id_pokemon", nullable = false)
    private Pokemon pokemon;

    /** 'Normal' o 'Shiny'. */
    @Column(name = "tipo_color", nullable = false, length = 6)
    private String tipoColor;

    @Column(name = "disponible", nullable = false)
    private Boolean disponible;

    /** RQ-25: VarianteColor (1:N) Imagen. */
    @OneToMany(mappedBy = "variante")
    @OrderBy("id ASC")
    private List<Imagen> imagenes = new ArrayList<>();

    protected VarianteColor() { }

    public Long getId() { return id; }
    public Pokemon getPokemon() { return pokemon; }
    public String getTipoColor() { return tipoColor; }
    public Boolean getDisponible() { return disponible; }
    public List<Imagen> getImagenes() { return imagenes; }
}
