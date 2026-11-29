package co.edu.unbosque.pokedex.entity;

import jakarta.persistence.*;

/** Tabla: habilidad (catálogo de habilidades). */
@Entity
@Table(name = "habilidad")
public class Habilidad {

    /** SMALLINT UNSIGNED -> Integer. */
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "id_habilidad")
    private Integer id;

    @Column(name = "nombre_habilidad", nullable = false, unique = true, length = 40)
    private String nombre;

    @Column(name = "descripcion", length = 255)
    private String descripcion;

    protected Habilidad() { }

    public Integer getId() { return id; }
    public String getNombre() { return nombre; }
    public String getDescripcion() { return descripcion; }
}
