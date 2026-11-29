package co.edu.unbosque.pokedex.entity;

import jakarta.persistence.*;

/**
 * Tabla: tipo  (RQ-6)
 * Catálogo de los 18 tipos elementales.
 * El color del tipo NO se guarda: es presentación y vive en Angular.
 */
@Entity
@Table(name = "tipo")
public class Tipo {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "id_tipo")
    private Short id;

    @Column(name = "nombre_tipo", nullable = false, unique = true, length = 20)
    private String nombre;

    protected Tipo() { }

    public Short getId() { return id; }
    public String getNombre() { return nombre; }
}
