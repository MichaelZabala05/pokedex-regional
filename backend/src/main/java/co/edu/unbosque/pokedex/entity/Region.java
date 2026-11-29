package co.edu.unbosque.pokedex.entity;

import jakarta.persistence.*;

import java.util.ArrayList;
import java.util.List;

/**
 * Tabla: region  (RQ-17)
 * Region (1:N) Subregion  y  Region (1:N) PokedexRegional.
 */
@Entity
@Table(name = "region")
public class Region {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "id_region")
    private Short id;

    @Column(name = "nombre_region", nullable = false, unique = true, length = 30)
    private String nombre;

    @OneToMany(mappedBy = "region")
    private List<Subregion> subregiones = new ArrayList<>();

    @OneToMany(mappedBy = "region")
    private List<PokedexRegional> pokedex = new ArrayList<>();

    protected Region() { }

    public Short getId() { return id; }
    public String getNombre() { return nombre; }
    public List<Subregion> getSubregiones() { return subregiones; }
    public List<PokedexRegional> getPokedex() { return pokedex; }
}
