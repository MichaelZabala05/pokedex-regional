package co.edu.unbosque.pokedex.repository;

import co.edu.unbosque.pokedex.entity.Idioma;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;

import java.util.List;

/** RQ-2: consultas de idiomas. */
public interface IdiomaRepository extends JpaRepository<Idioma, Short> {

    @Query("select i from Idioma i order by i.id")
    List<Idioma> listarTodos();
}
