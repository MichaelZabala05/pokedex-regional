package co.edu.unbosque.pokedex.entity;

import jakarta.persistence.*;

import java.util.HashSet;
import java.util.Set;

/**
 * Tabla: ataque
 * Movimientos con tipo, categoría, poder y precisión. Cada ataque se
 * registra una sola vez (nombre UNIQUE).
 * poder y precision son NULL cuando no aplican (ataques de estado o que
 * nunca fallan).
 */
@Entity
@Table(name = "ataque")
public class Ataque {

    /** SMALLINT UNSIGNED (0-65535) -> Integer en Java. */
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "id_ataque")
    private Integer id;

    @Column(name = "nombre_ataque", nullable = false, unique = true, length = 50)
    private String nombre;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "id_tipo", nullable = false)
    private Tipo tipo;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "id_categoria", nullable = false)
    private CategoriaAtaque categoria;

    /** TINYINT UNSIGNED -> Short. */
    @Column(name = "poder")
    private Short poder;

    /** "precision" es palabra reservada en MySQL: la columna es precision_ataque. */
    @Column(name = "precision_ataque")
    private Short precision;

    /** RQ-13: lado inverso de la N:M; el dueño es Pokemon.ataques. */
    @ManyToMany(mappedBy = "ataques")
    private Set<Pokemon> pokemon = new HashSet<>();

    protected Ataque() { }

    public Integer getId() { return id; }
    public String getNombre() { return nombre; }
    public Tipo getTipo() { return tipo; }
    public CategoriaAtaque getCategoria() { return categoria; }
    public Short getPoder() { return poder; }
    public Short getPrecision() { return precision; }
    public Set<Pokemon> getPokemon() { return pokemon; }
}
