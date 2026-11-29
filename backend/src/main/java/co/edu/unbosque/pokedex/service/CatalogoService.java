package co.edu.unbosque.pokedex.service;

import co.edu.unbosque.pokedex.dto.*;
import co.edu.unbosque.pokedex.entity.Ataque;
import co.edu.unbosque.pokedex.entity.VwPokemonResumen;
import co.edu.unbosque.pokedex.exception.NoEncontradoException;
import co.edu.unbosque.pokedex.repository.AtaqueRepository;
import co.edu.unbosque.pokedex.repository.AuditoriaBorradoRepository;
import co.edu.unbosque.pokedex.repository.GeneroRepository;
import co.edu.unbosque.pokedex.repository.IdiomaRepository;
import co.edu.unbosque.pokedex.repository.TipoRepository;
import co.edu.unbosque.pokedex.repository.VwPokemonResumenRepository;
import org.springframework.data.domain.PageRequest;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

/** Catálogos: idiomas, géneros, tipos, ataques y auditoría de borrados. */
@Service
@Transactional(readOnly = true)
public class CatalogoService {

    private final IdiomaRepository idiomaRepo;
    private final TipoRepository tipoRepo;
    private final AtaqueRepository ataqueRepo;
    private final VwPokemonResumenRepository resumenRepo;
    private final GeneroRepository generoRepo;
    private final AuditoriaBorradoRepository auditoriaRepo;

    public CatalogoService(IdiomaRepository idiomaRepo, TipoRepository tipoRepo,
                           AtaqueRepository ataqueRepo, VwPokemonResumenRepository resumenRepo,
                           GeneroRepository generoRepo, AuditoriaBorradoRepository auditoriaRepo) {
        this.idiomaRepo = idiomaRepo;
        this.tipoRepo = tipoRepo;
        this.ataqueRepo = ataqueRepo;
        this.resumenRepo = resumenRepo;
        this.generoRepo = generoRepo;
        this.auditoriaRepo = auditoriaRepo;
    }

    /** Catálogo de géneros (Macho, Hembra, Ambos, Sin género). */
    public List<GeneroDto> generos() {
        return generoRepo.listarTodos().stream()
                .map(g -> new GeneroDto(g.getId(), g.getNombre(), g.getDescripcion()))
                .toList();
    }

    /** Últimos borrados registrados por los triggers de auditoría. */
    public List<AuditoriaDto> auditoria() {
        return auditoriaRepo.ultimos(PageRequest.of(0, 50)).stream()
                .map(a -> new AuditoriaDto(a.getId(), a.getTablaAfectada(), a.getIdRegistro(),
                        a.getDetalle(), a.getUsuario(), a.getFechaBorrado()))
                .toList();
    }

    /** Catálogo de idiomas. */
    public List<IdiomaDto> idiomas() {
        return idiomaRepo.listarTodos().stream()
                .map(i -> new IdiomaDto(i.getId(), i.getNombre(), i.getCodigo()))
                .toList();
    }

    /** Tipos con su cantidad de Pokémon. */
    public List<TipoDto> tipos() {
        return tipoRepo.contarPokemonPorTipo();
    }

    /** Pokémon de un tipo, como principal o secundario. */
    public List<PokemonDeTipoDto> pokemonDeTipo(Short idTipo) {
        return resumenRepo.pokemonDeTipoConPosicion(idTipo).stream()
                .map(fila -> {
                    short posicion = ((Number) fila[0]).shortValue();
                    VwPokemonResumen r = (VwPokemonResumen) fila[1];
                    return new PokemonDeTipoDto(r.getNumeroNacional(), r.getNombreLatino(), r.getNombreJapones(),
                            posicion, posicion == 1 ? "Principal" : "Secundario", r.getImagenNormal());
                })
                .toList();
    }

    /** Búsqueda parcial de ataques (máximo 60 resultados). */
    public List<AtaqueDto> buscarAtaques(String texto) {
        String q = texto == null ? "" : texto.trim();
        if (q.length() > 50) {
            q = q.substring(0, 50);
        }
        return ataqueRepo.buscarConConteo(q, PageRequest.of(0, 60));
    }

    /** Un ataque y los Pokémon que lo aprenden. */
    public AtaqueConPokemonDto ataqueConPokemon(Integer idAtaque) {
        Ataque a = ataqueRepo.buscarPorId(idAtaque)
                .orElseThrow(() -> new NoEncontradoException("Ataque no encontrado."));
        List<PokemonResumenDto> pokemon = resumenRepo.pokemonDeAtaque(idAtaque).stream()
                .map(PokemonResumenDto::de)
                .toList();
        return new AtaqueConPokemonDto(a.getId(), a.getNombre(), pokemon);
    }
}
