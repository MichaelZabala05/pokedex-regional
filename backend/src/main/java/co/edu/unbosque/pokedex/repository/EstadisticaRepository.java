package co.edu.unbosque.pokedex.repository;

import co.edu.unbosque.pokedex.entity.Pokemon;
import co.edu.unbosque.pokedex.repository.fila.*;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.Repository;
import org.springframework.data.repository.query.Param;

import java.util.List;

/**
 * Consultas de la página de Estadísticas.
 * Son las consultas 5, 6, 7, 8, 9, 10 y 12 del script 09_consultas_avanzadas.sql.
 * La diferencia es que aquí los valores fijos del script (por ejemplo
 * 'Kanto' o "más de 30") llegan como parámetros desde la página.
 *
 * Se usa nativeQuery = true porque estas consultas usan cosas que JPQL no
 * tiene: INTERSECT, RANK() OVER, subconsultas en el FROM, la función
 * fn_cantidad_ataques y la vista vw_pokemon_region.
 *
 * Cada consulta devuelve una interfaz del paquete fila. Los nombres de sus
 * métodos tienen que ser iguales a los alias del SELECT (AS nombreTipo ->
 * getNombreTipo()).
 *
 * Las columnas poder e id_region son TINYINT UNSIGNED. Se devuelven con
 * CAST(... AS SIGNED) porque Hibernate lee TINYINT como Byte de Java, que
 * solo llega a 127, y había ataques con poder 150 que hacían fallar la página.
 */
public interface EstadisticaRepository extends Repository<Pokemon, Long> {

    /** Consulta 5: tipos con más de N Pokémon en cada región (GROUP BY y HAVING). N lo escribe el usuario. */
    @Query(value = """
            SELECT rg.nombre_region AS nombreRegion,
                   t.nombre_tipo    AS nombreTipo,
                   COUNT(DISTINCT pt.id_pokemon) AS cantidad
              FROM region rg
              JOIN vw_pokemon_region pr ON pr.id_region = rg.id_region
              JOIN pokemon_tipo pt      ON pt.id_pokemon = pr.id_pokemon
              JOIN tipo t               ON t.id_tipo = pt.id_tipo
             GROUP BY rg.id_region, rg.nombre_region, t.id_tipo, t.nombre_tipo
            HAVING COUNT(DISTINCT pt.id_pokemon) > :minimo
             ORDER BY rg.id_region, cantidad DESC
            """, nativeQuery = true)
    List<TipoPorRegionFila> tiposPorRegion(@Param("minimo") int minimo);

    /** Consulta 6: Pokémon con más ataques que el promedio (subconsulta en el WHERE y la función fn_cantidad_ataques). */
    @Query(value = """
            SELECT r.numero_nacional AS numeroNacional,
                   r.nombre_latino   AS nombreLatino,
                   r.imagen_normal   AS imagenNormal,
                   fn_cantidad_ataques(r.id_pokemon) AS ataques
              FROM vw_pokemon_resumen r
             WHERE fn_cantidad_ataques(r.id_pokemon) > (
                     SELECT AVG(x.total)
                       FROM (SELECT COUNT(*) AS total FROM pokemon_ataque GROUP BY id_pokemon) x)
             ORDER BY ataques DESC, r.numero_nacional
             LIMIT 15
            """, nativeQuery = true)
    List<PokemonVersatilFila> masVersatiles();

    /** Consulta 7: Pokémon que no tienen evolución (NOT EXISTS). Se muestran los primeros 30. */
    @Query(value = """
            SELECT r.numero_nacional AS numeroNacional,
                   r.nombre_latino   AS nombreLatino,
                   r.tipo_principal  AS tipoPrincipal,
                   r.imagen_normal   AS imagenNormal
              FROM vw_pokemon_resumen r
             WHERE NOT EXISTS (SELECT 1 FROM evolucion e WHERE e.id_pokemon_base = r.id_pokemon)
             ORDER BY r.numero_nacional
             LIMIT 30
            """, nativeQuery = true)
    List<PokemonSinEvolucionFila> sinEvolucion();

    /** Consulta 8: regiones que no tienen Pokémon (LEFT JOIN y filtro IS NULL). */
    @Query(value = """
            SELECT CAST(rg.id_region AS SIGNED) AS idRegion,
                   rg.nombre_region AS nombreRegion
              FROM region rg
              LEFT JOIN pokedex_regional pd          ON pd.id_region = rg.id_region
              LEFT JOIN pokemon_pokedex_regional ppr ON ppr.id_pokedex_regional = pd.id_pokedex_regional
             WHERE ppr.id_pokemon IS NULL
            """, nativeQuery = true)
    List<RegionSinPokemonFila> regionesSinPokemon();

    /** Consulta 9: cantidad de Pokémon, peso promedio y ataque más fuerte de cada tipo (COUNT, AVG y MAX). */
    @Query(value = """
            SELECT t.nombre_tipo         AS nombreTipo,
                   pk.cantidad_pokemon   AS cantidadPokemon,
                   pk.peso_promedio_kg   AS pesoPromedioKg,
                   CAST(at.poder_maximo AS SIGNED) AS poderMaximo,
                   (SELECT a.nombre_ataque FROM ataque a
                     WHERE a.id_tipo = t.id_tipo AND a.poder = at.poder_maximo
                     ORDER BY a.nombre_ataque LIMIT 1) AS ataqueMasPoderoso
              FROM tipo t
              JOIN (SELECT pt.id_tipo, COUNT(*) AS cantidad_pokemon, ROUND(AVG(p.peso_kg), 1) AS peso_promedio_kg
                      FROM pokemon_tipo pt JOIN pokemon p ON p.id_pokemon = pt.id_pokemon
                     GROUP BY pt.id_tipo) pk ON pk.id_tipo = t.id_tipo
              LEFT JOIN (SELECT id_tipo, MAX(poder) AS poder_maximo FROM ataque GROUP BY id_tipo) at
                     ON at.id_tipo = t.id_tipo
             ORDER BY pk.cantidad_pokemon DESC
            """, nativeQuery = true)
    List<ResumenTipoFila> resumenPorTipo();

    /** Consulta 10: Pokémon que están en las dos regiones que escoge el usuario (INTERSECT, desde MySQL 8.0.31). */
    @Query(value = """
            SELECT r.numero_nacional AS numeroNacional,
                   r.nombre_latino   AS nombreLatino,
                   r.imagen_normal   AS imagenNormal
              FROM vw_pokemon_resumen r
             WHERE r.id_pokemon IN (
                    SELECT id_pokemon FROM vw_pokemon_region WHERE id_region = :region1
                    INTERSECT
                    SELECT id_pokemon FROM vw_pokemon_region WHERE id_region = :region2)
             ORDER BY r.numero_nacional
            """, nativeQuery = true)
    List<PokemonCompartidoFila> compartidos(@Param("region1") short region1, @Param("region2") short region2);

    /** Consulta 12: los N ataques más fuertes de cada tipo (RANK() OVER con PARTITION BY). La página pide 3. */
    @Query(value = """
            SELECT nombre_tipo AS nombreTipo, puesto, nombre_ataque AS nombreAtaque,
                   CAST(poder AS SIGNED) AS poder
              FROM (SELECT t.nombre_tipo, a.nombre_ataque, a.poder,
                           RANK() OVER (PARTITION BY a.id_tipo ORDER BY a.poder DESC) AS puesto
                      FROM ataque a JOIN tipo t ON t.id_tipo = a.id_tipo
                     WHERE a.poder IS NOT NULL) ranking
             WHERE puesto <= :top
             ORDER BY nombreTipo, puesto, nombreAtaque
            """, nativeQuery = true)
    List<RankingAtaqueFila> rankingAtaques(@Param("top") int top);
}
