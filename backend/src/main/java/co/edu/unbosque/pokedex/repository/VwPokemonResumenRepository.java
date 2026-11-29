package co.edu.unbosque.pokedex.repository;

import co.edu.unbosque.pokedex.entity.VwPokemonResumen;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.util.List;
import java.util.Optional;

/**
 * Consultas sobre la vista vw_pokemon_resumen (un Pokémon por fila).
 * Ojo con la diferencia: las consultas JPQL usan los nombres de las clases y
 * atributos de Java (VwPokemonResumen, numeroNacional), y las nativas usan los
 * nombres de las tablas y columnas de MySQL (vw_pokemon_resumen, numero_nacional).
 */
public interface VwPokemonResumenRepository extends JpaRepository<VwPokemonResumen, Long> {

    /**
     * Filtros del listado (consultas 2 y 4 del script 09).
     * Es una sola consulta para todas las combinaciones de filtros. Cada filtro
     * tiene la forma (:x IS NULL OR condición): si el usuario no lo usó, el
     * parámetro llega en NULL y esa condición no filtra nada. Así no hay que
     * armar el SQL pegando textos.
     * - regiones: IN con las regiones marcadas. Como "IN ()" vacío da error en
     *   MySQL, cuando no hay regiones el servicio manda conRegiones = FALSE y
     *   una lista de relleno.
     * - numero y patron: buscar por número exacto o por parte del nombre en
     *   español, japonés o romaji.
     */
    String FILTRO = """
             WHERE (:conRegiones = FALSE
                    OR r.id_pokemon IN (SELECT pr.id_pokemon FROM vw_pokemon_region pr
                                         WHERE pr.id_region IN (:regiones)))
               AND (:tipo IS NULL
                    OR r.id_pokemon IN (SELECT pt.id_pokemon FROM pokemon_tipo pt WHERE pt.id_tipo = :tipo))
               AND (:genero IS NULL OR r.nombre_genero = :genero)
               AND (:ataque IS NULL
                    OR r.id_pokemon IN (SELECT pa.id_pokemon FROM pokemon_ataque pa WHERE pa.id_ataque = :ataque))
               AND (:numero IS NULL OR r.numero_nacional = :numero)
               AND (:patron IS NULL
                    OR r.id_pokemon IN (SELECT n.id_pokemon
                                          FROM nombre_pokemon n
                                          JOIN idioma i ON i.id_idioma = n.id_idioma
                                         WHERE i.codigo_idioma IN ('es-419', 'ja', 'ja-Latn')
                                           AND n.nombre LIKE :patron))
            """;

    /** Listado con los filtros, de a 24 por página (LIMIT y OFFSET). */
    @Query(value = "SELECT r.* FROM vw_pokemon_resumen r " + FILTRO
                 + " ORDER BY r.numero_nacional LIMIT :limite OFFSET :desplazamiento", nativeQuery = true)
    List<VwPokemonResumen> filtrar(@Param("conRegiones") boolean conRegiones,
                                   @Param("regiones") List<Short> regiones,
                                   @Param("tipo") Short idTipo,
                                   @Param("genero") String genero,
                                   @Param("ataque") Integer idAtaque,
                                   @Param("numero") Integer numero,
                                   @Param("patron") String patron,
                                   @Param("limite") int limite,
                                   @Param("desplazamiento") int desplazamiento);

    /** Cuántos Pokémon cumplen los filtros, para saber si hay más páginas. */
    @Query(value = "SELECT COUNT(*) FROM vw_pokemon_resumen r " + FILTRO, nativeQuery = true)
    long contar(@Param("conRegiones") boolean conRegiones,
                @Param("regiones") List<Short> regiones,
                @Param("tipo") Short idTipo,
                @Param("genero") String genero,
                @Param("ataque") Integer idAtaque,
                @Param("numero") Integer numero,
                @Param("patron") String patron);

    /** RQ-4: identificar un Pokémon por su número nacional. */
    @Query("select r from VwPokemonResumen r where r.numeroNacional = :numero")
    Optional<VwPokemonResumen> buscarPorNumero(@Param("numero") Integer numero);

    /** RQ-8: Pokémon de un tipo y si lo tienen como principal o secundario. Cada fila trae [posicion, resumen]. */
    @Query("select pt.posicion, r from PokemonTipo pt, VwPokemonResumen r "
         + "where r.idPokemon = pt.id.idPokemon and pt.id.idTipo = :idTipo "
         + "order by r.numeroNacional")
    List<Object[]> pokemonDeTipoConPosicion(@Param("idTipo") Short idTipo);

    /** RQ-13: Pokémon que aprenden un ataque. */
    @Query("select r from VwPokemonResumen r where r.idPokemon in "
         + "(select p.id from Ataque a join a.pokemon p where a.id = :idAtaque) "
         + "order by r.numeroNacional")
    List<VwPokemonResumen> pokemonDeAtaque(@Param("idAtaque") Integer idAtaque);

    /** RQ-21: Pokémon de una Pokédex regional con su número regional. Cada fila trae [numeroRegional, resumen]. */
    @Query("select ppr.numeroRegional, r from PokemonPokedexRegional ppr, VwPokemonResumen r "
         + "where r.idPokemon = ppr.id.idPokemon and ppr.id.idPokedexRegional = :idPokedex "
         + "order by ppr.numeroRegional")
    List<Object[]> pokemonDePokedex(@Param("idPokedex") Integer idPokedex);

    /** RQ-22: Pokémon que habitan una subregión. */
    @Query("select r from VwPokemonResumen r where r.idPokemon in "
         + "(select p.id from Subregion s join s.pokemon p where s.id = :idSubregion) "
         + "order by r.numeroNacional")
    List<VwPokemonResumen> pokemonDeSubregion(@Param("idSubregion") Integer idSubregion);
}
