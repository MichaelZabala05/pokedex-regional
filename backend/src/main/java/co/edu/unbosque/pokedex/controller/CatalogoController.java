package co.edu.unbosque.pokedex.controller;

import co.edu.unbosque.pokedex.dto.AtaqueConPokemonDto;
import co.edu.unbosque.pokedex.dto.AtaqueDto;
import co.edu.unbosque.pokedex.dto.AuditoriaDto;
import co.edu.unbosque.pokedex.dto.GeneroDto;
import co.edu.unbosque.pokedex.dto.IdiomaDto;
import co.edu.unbosque.pokedex.dto.PokemonDeTipoDto;
import co.edu.unbosque.pokedex.dto.TipoDto;
import co.edu.unbosque.pokedex.service.CatalogoService;
import org.springframework.web.bind.annotation.*;

import java.util.List;

/** Endpoints de catálogos: idiomas, géneros, tipos, ataques y auditoría. */
@RestController
@RequestMapping("/api")
public class CatalogoController {

    private final CatalogoService servicio;

    public CatalogoController(CatalogoService servicio) {
        this.servicio = servicio;
    }

    /** GET /api/idiomas */
    @GetMapping("/idiomas")
    public List<IdiomaDto> idiomas() {
        return servicio.idiomas();
    }

    /** GET /api/generos */
    @GetMapping("/generos")
    public List<GeneroDto> generos() {
        return servicio.generos();
    }

    /** GET /api/auditoria: últimos borrados (los registran los triggers de la BD). */
    @GetMapping("/auditoria")
    public List<AuditoriaDto> auditoria() {
        return servicio.auditoria();
    }

    /** GET /api/tipos */
    @GetMapping("/tipos")
    public List<TipoDto> tipos() {
        return servicio.tipos();
    }

    /** GET /api/tipos/10/pokemon */
    @GetMapping("/tipos/{id}/pokemon")
    public List<PokemonDeTipoDto> pokemonDeTipo(@PathVariable Short id) {
        return servicio.pokemonDeTipo(id);
    }

    /** GET /api/ataques?q=lanza */
    @GetMapping("/ataques")
    public List<AtaqueDto> ataques(@RequestParam(defaultValue = "") String q) {
        return servicio.buscarAtaques(q);
    }

    /** GET /api/ataques/53/pokemon */
    @GetMapping("/ataques/{id}/pokemon")
    public AtaqueConPokemonDto pokemonDeAtaque(@PathVariable Integer id) {
        return servicio.ataqueConPokemon(id);
    }
}
