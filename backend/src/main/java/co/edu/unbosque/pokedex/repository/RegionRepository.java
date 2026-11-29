package co.edu.unbosque.pokedex.repository;

import co.edu.unbosque.pokedex.entity.Region;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;

import java.util.List;

/** RQ-17: consultas de regiones. */
public interface RegionRepository extends JpaRepository<Region, Short> {

    @Query("select r from Region r order by r.id")
    List<Region> listarTodas();

    @Query("select count(r) from Region r")
    long contar();
}
