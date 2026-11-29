package co.edu.unbosque.pokedex.entity;

import jakarta.persistence.*;

/**
 * Tabla: imagen  (RQ-25, RQ-26)
 * Cuelga de la VARIANTE (no del Pokémon): cambiar a Shiny es leer las
 * imágenes de la otra variante. Se guarda la URL, no el archivo binario.
 */
@Entity
@Table(name = "imagen")
public class Imagen {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "id_imagen")
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "id_variante", nullable = false)
    private VarianteColor variante;

    @Column(name = "url_imagen", nullable = false, unique = true, length = 255)
    private String url;

    @Column(name = "formato_imagen", nullable = false, length = 5)
    private String formato;

    protected Imagen() { }

    public Long getId() { return id; }
    public VarianteColor getVariante() { return variante; }
    public String getUrl() { return url; }
    public String getFormato() { return formato; }
}
