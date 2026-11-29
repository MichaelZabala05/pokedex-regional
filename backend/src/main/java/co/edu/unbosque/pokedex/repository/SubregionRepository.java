package co.edu.unbosque.pokedex.repository;

import co.edu.unbosque.pokedex.dto.SubregionDto;
import co.edu.unbosque.pokedex.entity.Subregion;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.util.List;
import java.util.Optional;

/** RQ-18: consultas de subregiones. */
public interface SubregionRepository extends JpaRepository<Subregion, Integer> {

    @Query("select new co.edu.unbosque.pokedex.dto.SubregionDto(s.id, rg.id, s.nombre, count(p)) "
         + "from Subregion s join s.region rg left join s.pokemon p "
         + "group by s.id, rg.id, s.nombre order by s.nombre")
    List<SubregionDto> listarConConteo();

    /** Con join fetch la región principal viene en la misma consulta y no en una aparte. */
    @Query("select s from Subregion s join fetch s.region where s.id = :id")
    Optional<Subregion> buscarPorId(@Param("id") Integer id);
}
