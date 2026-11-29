package co.edu.unbosque.pokedex.repository;

import co.edu.unbosque.pokedex.entity.Pokemon;
import co.edu.unbosque.pokedex.repository.fila.EtapaEvolucionFila;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.util.List;
import java.util.Optional;

/**
 * Consultas sobre la tabla pokemon y llamadas a los procedimientos.
 *
 * En todo el back se decidió escribir cada consulta con @Query (JPQL o SQL
 * nativo). No se usan findById, findAll, save ni los métodos que Spring arma
 * a partir del nombre, para que cada sentencia que llega a la base se pueda
 * leer en el código.
 *
 * Los valores siempre van como parámetros (:numero, :nombre, etc.) y nunca
 * pegados al texto del SQL, así no hay riesgo de inyección SQL.
 */
public interface PokemonRepository extends JpaRepository<Pokemon, Long> {

    /** El Pokémon completo, para armar la ficha con sus nombres, tipos, variantes, etc. */
    @Query("select p from Pokemon p where p.id = :id")
    Optional<Pokemon> buscarPorId(@Param("id") Long id);

    /** Cuántos Pokémon hay (se muestra en la portada). */
    @Query("select count(p) from Pokemon p")
    long contar();

    /** Número del Pokémon anterior, para el botón de la ficha. */
    @Query("select max(p.numeroNacional) from Pokemon p where p.numeroNacional < :numero")
    Integer anterior(@Param("numero") Integer numero);

    /** Número del Pokémon siguiente, para el botón de la ficha. */
    @Query("select min(p.numeroNacional) from Pokemon p where p.numeroNacional > :numero")
    Integer siguiente(@Param("numero") Integer numero);

    /** Revisa que haya conexión con la base (GET /api/salud). */
    @Query(value = "SELECT 1", nativeQuery = true)
    Integer ping();

    // Consulta 11 del script 09: cadena evolutiva completa con WITH RECURSIVE.
    // Primero sube hasta el Pokémon base y después baja por todas las ramas
    // (por ejemplo las 8 evoluciones de Eevee). Aquí el número llega como parámetro.
    @Query(value = """
            WITH RECURSIVE
              ancestros AS (
                SELECT p.id_pokemon, 0 AS saltos FROM pokemon p WHERE p.numero_nacional = :numero
                UNION ALL
                SELECT e.id_pokemon_base, a.saltos + 1
                  FROM ancestros a JOIN evolucion e ON e.id_pokemon_evolucion = a.id_pokemon
              ),
              raiz AS (SELECT id_pokemon FROM ancestros ORDER BY saltos DESC LIMIT 1),
              cadena AS (
                SELECT r.id_pokemon, CAST(NULL AS UNSIGNED) AS id_preevolucion, 1 AS etapa,
                       CAST(NULL AS CHAR(60)) AS metodo, CAST(NULL AS UNSIGNED) AS nivel_minimo
                  FROM raiz r
                UNION ALL
                SELECT e.id_pokemon_evolucion, e.id_pokemon_base, c.etapa + 1, m.nombre_metodo, e.nivel_minimo
                  FROM cadena c
                  JOIN evolucion e        ON e.id_pokemon_base = c.id_pokemon
                  JOIN metodo_evolucion m ON m.id_metodo = e.id_metodo
              )
            SELECT c.etapa             AS etapa,
                   r.numero_nacional   AS numeroNacional,
                   r.nombre_latino     AS nombreLatino,
                   r.imagen_normal     AS imagenNormal,
                   pre.numero_nacional AS evolucionaDe,
                   c.metodo            AS metodo,
                   CAST(c.nivel_minimo AS SIGNED) AS nivelMinimo
              FROM cadena c
              JOIN vw_pokemon_resumen r        ON r.id_pokemon = c.id_pokemon
              LEFT JOIN vw_pokemon_resumen pre ON pre.id_pokemon = c.id_preevolucion
             ORDER BY c.etapa, r.numero_nacional
            """, nativeQuery = true)
    List<EtapaEvolucionFila> cadenaEvolutiva(@Param("numero") int numero);

    // Para crear, editar y eliminar se llaman los procedimientos de
    // 02_logica.sql, que tienen la transacción con COMMIT y ROLLBACK.
    // El usuario pokedex_app no puede hacer INSERT, UPDATE ni DELETE directo,
    // solo EXECUTE, así que la única forma de escribir es por ellos.
    // NULLIF(:x, '') es para que un campo vacío del formulario llegue como NULL.

    /** Crear (sp_registrar_pokemon). Devuelve el id_pokemon nuevo. */
    @Transactional
    @Query(value = "CALL sp_registrar_pokemon(:numero, :nombre, :tipo1, NULLIF(:tipo2, ''), "
                 + ":genero, :altura, :peso, NULLIF(:descripcion, ''))", nativeQuery = true)
    Long registrar(@Param("numero") Integer numero,
                   @Param("nombre") String nombre,
                   @Param("tipo1") String tipoPrincipal,
                   @Param("tipo2") String tipoSecundario,
                   @Param("genero") String genero,
                   @Param("altura") BigDecimal alturaM,
                   @Param("peso") BigDecimal pesoKg,
                   @Param("descripcion") String descripcion);

    /** Editar (sp_actualizar_pokemon). El número nacional se usa para buscarlo y no cambia. */
    @Transactional
    @Query(value = "CALL sp_actualizar_pokemon(:numero, :nombre, :tipo1, NULLIF(:tipo2, ''), "
                 + ":genero, :altura, :peso, NULLIF(:descripcion, ''))", nativeQuery = true)
    Long actualizar(@Param("numero") Integer numero,
                    @Param("nombre") String nombre,
                    @Param("tipo1") String tipoPrincipal,
                    @Param("tipo2") String tipoSecundario,
                    @Param("genero") String genero,
                    @Param("altura") BigDecimal alturaM,
                    @Param("peso") BigDecimal pesoKg,
                    @Param("descripcion") String descripcion);

    /** Eliminar (sp_eliminar_pokemon). Devuelve el texto de lo que se borró. */
    @Transactional
    @Query(value = "CALL sp_eliminar_pokemon(:numero)", nativeQuery = true)
    String eliminar(@Param("numero") Integer numero);

    /** Significado de un nombre (sp_registrar_significado). Lleva @Modifying porque no devuelve filas. */
    @Transactional
    @Modifying
    @Query(value = "CALL sp_registrar_significado(:numero, :idioma, :significado, NULLIF(:origen, ''))",
           nativeQuery = true)
    void registrarSignificado(@Param("numero") Integer numero,
                              @Param("idioma") String codigoIdioma,
                              @Param("significado") String significado,
                              @Param("origen") String origenEtimologico);
}
