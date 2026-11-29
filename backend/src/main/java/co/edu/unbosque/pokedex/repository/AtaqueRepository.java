package co.edu.unbosque.pokedex.repository;

import co.edu.unbosque.pokedex.dto.AtaqueDto;
import co.edu.unbosque.pokedex.entity.Ataque;
import co.edu.unbosque.pokedex.repository.fila.AtaqueDePokemonFila;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.util.List;
import java.util.Optional;

/** RQ-10 y RQ-13: consultas de ataques. */
public interface AtaqueRepository extends JpaRepository<Ataque, Integer> {

    /** Buscar ataques por parte del nombre, con cuántos Pokémon aprenden cada uno. */
    @Query("select new co.edu.unbosque.pokedex.dto.AtaqueDto(a.id, a.nombre, count(p)) "
         + "from Ataque a left join a.pokemon p "
         + "where a.nombre like concat('%', :texto, '%') "
         + "group by a.id, a.nombre order by a.nombre")
    List<AtaqueDto> buscarConConteo(@Param("texto") String texto, Pageable pageable);

    @Query("select a from Ataque a where a.id = :id")
    Optional<Ataque> buscarPorId(@Param("id") Integer id);

    @Query("select count(a) from Ataque a")
    long contar();

    /**
     * Consulta 3 del script 09: ataques de un Pokémon, del más fuerte al más débil.
     * Poder y precisión van con CAST(... AS SIGNED) por lo mismo que en
     * EstadisticaRepository: son TINYINT y Hibernate los leería como Byte.
     */
    @Query(value = """
            SELECT a.id_ataque        AS idAtaque,
                   a.nombre_ataque    AS nombreAtaque,
                   t.nombre_tipo      AS tipo,
                   c.nombre_categoria AS categoria,
                   CAST(a.poder AS SIGNED)            AS poder,
                   CAST(a.precision_ataque AS SIGNED) AS precisionAtaque
              FROM pokemon p
              JOIN pokemon_ataque pa  ON pa.id_pokemon = p.id_pokemon
              JOIN ataque a           ON a.id_ataque = pa.id_ataque
              JOIN tipo t             ON t.id_tipo = a.id_tipo
              JOIN categoria_ataque c ON c.id_categoria = a.id_categoria
             WHERE p.numero_nacional = :numero
             ORDER BY a.poder IS NULL, a.poder DESC, a.nombre_ataque
            """, nativeQuery = true)
    List<AtaqueDePokemonFila> ataquesDePokemon(@Param("numero") int numero);
}
