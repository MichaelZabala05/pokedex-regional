package co.edu.unbosque.pokedex.repository;

import co.edu.unbosque.pokedex.entity.AuditoriaBorrado;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;

import java.util.List;

/** Historial de borrados. La tabla la llenan los triggers de la base, aquí solo se lee. */
public interface AuditoriaBorradoRepository extends JpaRepository<AuditoriaBorrado, Long> {

    /** Los últimos borrados primero. El Pageable dice cuántos traer (LIMIT). */
    @Query("select a from AuditoriaBorrado a order by a.fechaBorrado desc, a.id desc")
    List<AuditoriaBorrado> ultimos(Pageable limite);
}
