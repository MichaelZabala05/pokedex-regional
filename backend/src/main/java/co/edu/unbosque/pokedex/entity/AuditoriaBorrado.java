package co.edu.unbosque.pokedex.entity;

import jakarta.persistence.*;
import org.hibernate.annotations.Immutable;

import java.time.LocalDateTime;

/**
 * Tabla: auditoria_borrado. La llenan los triggers BEFORE DELETE de la base
 * de datos; la aplicación solo la LEE (@Immutable).
 */
@Entity
@Immutable
@Table(name = "auditoria_borrado")
public class AuditoriaBorrado {

    @Id
    @Column(name = "id_auditoria")
    private Long id;

    @Column(name = "tabla_afectada")
    private String tablaAfectada;

    @Column(name = "id_registro")
    private Long idRegistro;

    @Column(name = "detalle")
    private String detalle;

    @Column(name = "usuario")
    private String usuario;

    @Column(name = "fecha_borrado")
    private LocalDateTime fechaBorrado;

    protected AuditoriaBorrado() { }

    public Long getId() { return id; }
    public String getTablaAfectada() { return tablaAfectada; }
    public Long getIdRegistro() { return idRegistro; }
    public String getDetalle() { return detalle; }
    public String getUsuario() { return usuario; }
    public LocalDateTime getFechaBorrado() { return fechaBorrado; }
}
