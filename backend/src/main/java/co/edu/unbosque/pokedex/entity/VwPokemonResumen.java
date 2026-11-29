package co.edu.unbosque.pokedex.entity;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.Id;
import jakarta.persistence.Table;
import org.hibernate.annotations.Immutable;

import java.math.BigDecimal;

/**
 * VISTA: vw_pokemon_resumen
 * No es una tabla: es la vista creada en 02_logica.sql que junta en una
 * sola fila el número, los nombres, los tipos y la imagen principal.
 *
 * @Immutable: Hibernate la trata como de solo lectura (nunca hace
 * INSERT/UPDATE sobre ella). Se usa para las listas y búsquedas, así no
 * hay que cargar todas las relaciones de cada Pokémon.
 */
@Entity
@Immutable
@Table(name = "vw_pokemon_resumen")
public class VwPokemonResumen {

    @Id
    @Column(name = "id_pokemon")
    private Long idPokemon;

    @Column(name = "numero_nacional")
    private Integer numeroNacional;

    @Column(name = "nombre_latino")
    private String nombreLatino;

    @Column(name = "nombre_japones")
    private String nombreJapones;

    @Column(name = "nombre_romaji")
    private String nombreRomaji;

    @Column(name = "tipo_principal")
    private String tipoPrincipal;

    @Column(name = "tipo_secundario")
    private String tipoSecundario;

    @Column(name = "nombre_genero")
    private String nombreGenero;

    @Column(name = "altura_m")
    private BigDecimal alturaM;

    @Column(name = "peso_kg")
    private BigDecimal pesoKg;

    @Column(name = "imagen_normal")
    private String imagenNormal;

    protected VwPokemonResumen() { }

    public Long getIdPokemon() { return idPokemon; }
    public Integer getNumeroNacional() { return numeroNacional; }
    public String getNombreLatino() { return nombreLatino; }
    public String getNombreJapones() { return nombreJapones; }
    public String getNombreRomaji() { return nombreRomaji; }
    public String getTipoPrincipal() { return tipoPrincipal; }
    public String getTipoSecundario() { return tipoSecundario; }
    public String getNombreGenero() { return nombreGenero; }
    public BigDecimal getAlturaM() { return alturaM; }
    public BigDecimal getPesoKg() { return pesoKg; }
    public String getImagenNormal() { return imagenNormal; }
}
