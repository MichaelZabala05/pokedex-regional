package co.edu.unbosque.pokedex.entity;

import jakarta.persistence.*;

/**
 * Tabla: genero (catálogo: Macho, Hembra, Ambos, Sin género).
 * Se usa un catálogo y no texto libre para que solo existan valores válidos.
 */
@Entity
@Table(name = "genero")
public class Genero {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "id_genero")
    private Short id;

    @Column(name = "nombre_genero", nullable = false, unique = true, length = 20)
    private String nombre;

    @Column(name = "descripcion", nullable = false, length = 100)
    private String descripcion;

    protected Genero() { }

    public Short getId() { return id; }
    public String getNombre() { return nombre; }
    public String getDescripcion() { return descripcion; }
}
