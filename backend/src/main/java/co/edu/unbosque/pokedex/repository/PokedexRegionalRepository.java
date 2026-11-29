package co.edu.unbosque.pokedex.repository;

import co.edu.unbosque.pokedex.dto.PokedexRegionalDto;
import co.edu.unbosque.pokedex.entity.PokedexRegional;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.util.List;
import java.util.Optional;

/** RQ-19: consultas de Pokédex regionales. */
public interface PokedexRegionalRepository extends JpaRepository<PokedexRegional, Integer> {

    @Query("select new co.edu.unbosque.pokedex.dto.PokedexRegionalDto(pd.id, rg.id, pd.nombre, count(ppr.numeroRegional)) "
         + "from PokedexRegional pd join pd.region rg left join pd.registros ppr "
         + "group by pd.id, rg.id, pd.nombre order by pd.id")
    List<PokedexRegionalDto> listarConConteo();

    /** Con join fetch la región viene en la misma consulta y no en una aparte. */
    @Query("select pd from PokedexRegional pd join fetch pd.region where pd.id = :id")
    Optional<PokedexRegional> buscarPorId(@Param("id") Integer id);
}
