package co.edu.unbosque.pokedex.entity;

import jakarta.persistence.*;

/** Tabla: categoria_ataque (catálogo: Físico, Especial, Estado). */
@Entity
@Table(name = "categoria_ataque")
public class CategoriaAtaque {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "id_categoria")
    private Short id;

    @Column(name = "nombre_categoria", nullable = false, unique = true, length = 10)
    private String nombre;

    protected CategoriaAtaque() { }

    public Short getId() { return id; }
    public String getNombre() { return nombre; }
}
