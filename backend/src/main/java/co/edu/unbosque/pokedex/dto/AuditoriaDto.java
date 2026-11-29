package co.edu.unbosque.pokedex.dto;

import java.time.LocalDateTime;

/** Fila de la tabla auditoria_borrado (quién, cuándo y qué se borró). */
public record AuditoriaDto(
        Long idAuditoria,
        String tablaAfectada,
        Long idRegistro,
        String detalle,
        String usuario,
        LocalDateTime fechaBorrado) { }
