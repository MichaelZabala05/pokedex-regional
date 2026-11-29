package co.edu.unbosque.pokedex.controller;

import co.edu.unbosque.pokedex.dto.ResumenDto;
import co.edu.unbosque.pokedex.service.PokemonService;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.Map;

/** Estado de la API y cifras de la portada. */
@RestController
@RequestMapping("/api")
public class SaludController {

    private final PokemonService pokemonService;

    public SaludController(PokemonService pokemonService) {
        this.pokemonService = pokemonService;
    }

    /** GET /api/salud: comprueba que la API responde y que hay conexión con MySQL. */
    @GetMapping("/salud")
    public Map<String, String> salud() {
        pokemonService.ping();   // @Query("SELECT 1") en PokemonRepository
        return Map.of("estado", "ok");
    }

    /** RQ-27: GET /api/resumen */
    @GetMapping("/resumen")
    public ResumenDto resumen() {
        return pokemonService.resumen();
    }
}
