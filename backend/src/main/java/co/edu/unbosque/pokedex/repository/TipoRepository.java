package co.edu.unbosque.pokedex.repository;

import co.edu.unbosque.pokedex.dto.TipoDto;
import co.edu.unbosque.pokedex.entity.Tipo;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;

import java.util.List;

/** RQ-6: consultas de tipos. */
public interface TipoRepository extends JpaRepository<Tipo, Short> {

    /** Cada tipo con cuántos Pokémon lo tienen. Es LEFT JOIN para que salgan también los tipos sin Pokémon. */
    @Query("select new co.edu.unbosque.pokedex.dto.TipoDto(t.id, t.nombre, count(pt.posicion)) "
         + "from Tipo t left join PokemonTipo pt on pt.id.idTipo = t.id "
         + "group by t.id, t.nombre order by t.nombre")
    List<TipoDto> contarPokemonPorTipo();

    @Query("select count(t) from Tipo t")
    long contar();
}
