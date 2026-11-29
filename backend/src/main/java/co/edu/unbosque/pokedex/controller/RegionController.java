package co.edu.unbosque.pokedex.controller;

import co.edu.unbosque.pokedex.dto.PokemonDeListaDto;
import co.edu.unbosque.pokedex.dto.RegionDto;
import co.edu.unbosque.pokedex.service.RegionService;
import org.springframework.web.bind.annotation.*;

import java.util.List;

/** Endpoints de regiones, Pokédex regionales y subregiones. */
@RestController
@RequestMapping("/api")
public class RegionController {

    private final RegionService servicio;

    public RegionController(RegionService servicio) {
        this.servicio = servicio;
    }

    /** RQ-17, RQ-18, RQ-19: GET /api/regiones */
    @GetMapping("/regiones")
    public List<RegionDto> regiones() {
        return servicio.regiones();
    }

    /** RQ-21: GET /api/pokedex/3/pokemon */
    @GetMapping("/pokedex/{id}/pokemon")
    public List<PokemonDeListaDto> pokemonDePokedex(@PathVariable Integer id) {
        return servicio.pokemonDePokedex(id);
    }

    /** RQ-22: GET /api/subregiones/10/pokemon */
    @GetMapping("/subregiones/{id}/pokemon")
    public List<PokemonDeListaDto> pokemonDeSubregion(@PathVariable Integer id) {
        return servicio.pokemonDeSubregion(id);
    }
}
