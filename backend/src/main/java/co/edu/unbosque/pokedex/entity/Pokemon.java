package co.edu.unbosque.pokedex.entity;

import jakarta.persistence.*;

import java.math.BigDecimal;
import java.time.LocalDateTime;

import java.util.ArrayList;
import java.util.HashSet;
import java.util.List;
import java.util.Set;

/**
 * Tabla: pokemon
 * Entidad central del modelo: número, género, altura, peso y descripción.
 * El nombre NO está aquí: vive en NombrePokemon (uno por idioma), para no
 * guardar dos veces el nombre en español (3FN).
 *
 * Relaciones:
 *  - 1:N con NombrePokemon, VarianteColor
 *  - N:1 con Genero (catálogo)
 *  - N:M con Tipo, PokedexRegional y Habilidad mediante entidades intermedias
 *    (PokemonTipo, PokemonPokedexRegional, PokemonHabilidad) porque la
 *    relación TIENE atributos propios (posicion_tipo, numero_regional, es_oculta).
 *  - N:M con Ataque y Subregion mediante @ManyToMany + @JoinTable porque
 *    las tablas puente (pokemon_ataque, pokemon_subregion) NO tienen
 *    atributos propios: solo las dos claves foráneas.
 */
@Entity
@Table(name = "pokemon")
public class Pokemon {

    /** Clave surrogate (técnica). INT UNSIGNED en MySQL -> Long en Java. */
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "id_pokemon")
    private Long id;

    /** Clave de negocio: única e inmutable (updatable = false + trigger en la BD). */
    @Column(name = "numero_nacional", nullable = false, unique = true, updatable = false)
    private Integer numeroNacional;

    /** FK al catálogo genero (Macho, Hembra, Ambos, Sin género). */
    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "id_genero", nullable = false)
    private Genero genero;

    /** DECIMAL(4,1) en metros: BigDecimal guarda el valor exacto (sin errores de redondeo). */
    @Column(name = "altura_m", nullable = false, precision = 4, scale = 1)
    private BigDecimal alturaM;

    @Column(name = "peso_kg", nullable = false, precision = 5, scale = 1)
    private BigDecimal pesoKg;

    @Column(name = "descripcion", length = 500)
    private String descripcion;

    /** DEFAULT CURRENT_TIMESTAMP: lo pone MySQL, la aplicación no lo escribe. */
    @Column(name = "fecha_registro", insertable = false, updatable = false)
    private LocalDateTime fechaRegistro;

    @OneToMany(mappedBy = "pokemon")
    private List<NombrePokemon> nombres = new ArrayList<>();

    @OneToMany(mappedBy = "pokemon")
    @OrderBy("posicion ASC")
    private List<PokemonTipo> tipos = new ArrayList<>();

    @OneToMany(mappedBy = "pokemon")
    private List<VarianteColor> variantes = new ArrayList<>();

    @OneToMany(mappedBy = "pokemon")
    private List<PokemonPokedexRegional> pokedexRegionales = new ArrayList<>();

    @OneToMany(mappedBy = "pokemon")
    private List<PokemonHabilidad> habilidades = new ArrayList<>();

    /** RQ-11: tabla puente pokemon_ataque (solo FKs). */
    @ManyToMany
    @JoinTable(name = "pokemon_ataque",
            joinColumns = @JoinColumn(name = "id_pokemon"),
            inverseJoinColumns = @JoinColumn(name = "id_ataque"))
    private Set<Ataque> ataques = new HashSet<>();

    /** RQ-22: tabla puente pokemon_subregion (solo FKs). */
    @ManyToMany
    @JoinTable(name = "pokemon_subregion",
            joinColumns = @JoinColumn(name = "id_pokemon"),
            inverseJoinColumns = @JoinColumn(name = "id_subregion"))
    private Set<Subregion> subregiones = new HashSet<>();

    protected Pokemon() {
        // Constructor vacío requerido por JPA
    }

    public Long getId() { return id; }
    public Integer getNumeroNacional() { return numeroNacional; }
    public Genero getGenero() { return genero; }
    public BigDecimal getAlturaM() { return alturaM; }
    public BigDecimal getPesoKg() { return pesoKg; }
    public String getDescripcion() { return descripcion; }
    public LocalDateTime getFechaRegistro() { return fechaRegistro; }
    public List<PokemonHabilidad> getHabilidades() { return habilidades; }
    public List<NombrePokemon> getNombres() { return nombres; }
    public List<PokemonTipo> getTipos() { return tipos; }
    public List<VarianteColor> getVariantes() { return variantes; }
    public List<PokemonPokedexRegional> getPokedexRegionales() { return pokedexRegionales; }
    public Set<Ataque> getAtaques() { return ataques; }
    public Set<Subregion> getSubregiones() { return subregiones; }
}
