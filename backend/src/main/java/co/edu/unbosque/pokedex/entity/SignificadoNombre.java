package co.edu.unbosque.pokedex.entity;

import jakarta.persistence.*;

/**
 * Tabla: significado_nombre  (RQ-3)
 * NombrePokemon (1:1) SignificadoNombre.
 * La relación 1:1 se garantiza con id_nombre UNIQUE.
 */
@Entity
@Table(name = "significado_nombre")
public class SignificadoNombre {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "id_significado")
    private Long id;

    /** Lado dueño de la relación 1:1: aquí está la FK (unique = true). */
    @OneToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "id_nombre", nullable = false, unique = true)
    private NombrePokemon nombrePokemon;

    @Column(name = "significado", nullable = false, length = 255)
    private String significado;

    @Column(name = "origen_etimologico", length = 255)
    private String origenEtimologico;

    protected SignificadoNombre() { }

    public Long getId() { return id; }
    public NombrePokemon getNombrePokemon() { return nombrePokemon; }
    public String getSignificado() { return significado; }
    public String getOrigenEtimologico() { return origenEtimologico; }
}
