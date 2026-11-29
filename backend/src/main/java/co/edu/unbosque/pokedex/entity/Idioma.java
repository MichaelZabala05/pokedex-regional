package co.edu.unbosque.pokedex.entity;

import jakarta.persistence.*;

/**
 * Tabla: idioma  (RQ-2)
 * Catálogo de idiomas. Agregar un idioma es un INSERT, no un ALTER TABLE.
 */
@Entity
@Table(name = "idioma")
public class Idioma {

    /** TINYINT UNSIGNED (0-255) -> Short en Java. */
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "id_idioma")
    private Short id;

    @Column(name = "nombre_idioma", nullable = false, unique = true, length = 40)
    private String nombre;

    /** Código BCP-47: es-419, ja, ja-Latn, en. */
    @Column(name = "codigo_idioma", nullable = false, unique = true, length = 10)
    private String codigo;

    protected Idioma() { }

    public Short getId() { return id; }
    public String getNombre() { return nombre; }
    public String getCodigo() { return codigo; }
}
