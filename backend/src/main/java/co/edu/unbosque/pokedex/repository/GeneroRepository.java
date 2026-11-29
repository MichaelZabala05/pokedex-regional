package co.edu.unbosque.pokedex.repository;

import co.edu.unbosque.pokedex.entity.Genero;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;

import java.util.List;

/** Consultas de géneros. */
public interface GeneroRepository extends JpaRepository<Genero, Short> {

    @Query("select g from Genero g order by g.id")
    List<Genero> listarTodos();
}
