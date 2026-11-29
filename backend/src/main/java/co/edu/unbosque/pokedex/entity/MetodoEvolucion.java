package co.edu.unbosque.pokedex.entity;

import jakarta.persistence.*;

/** Tabla: metodo_evolucion (catálogo: Subir de nivel, Usar objeto, Intercambio...). */
@Entity
@Table(name = "metodo_evolucion")
public class MetodoEvolucion {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "id_metodo")
    private Short id;

    @Column(name = "nombre_metodo", nullable = false, unique = true, length = 60)
    private String nombre;

    protected MetodoEvolucion() { }

    public Short getId() { return id; }
    public String getNombre() { return nombre; }
}
