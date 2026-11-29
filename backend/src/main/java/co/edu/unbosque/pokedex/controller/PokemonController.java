package co.edu.unbosque.pokedex.controller;

import co.edu.unbosque.pokedex.dto.FichaPokemonDto;
import co.edu.unbosque.pokedex.dto.FiltroPokemon;
import co.edu.unbosque.pokedex.dto.PaginaDto;
import co.edu.unbosque.pokedex.dto.PokemonResumenDto;
import co.edu.unbosque.pokedex.dto.RegistroPokemonRequest;
import co.edu.unbosque.pokedex.dto.RegistroSignificadoRequest;
import co.edu.unbosque.pokedex.service.PokemonService;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;

/**
 * Endpoints de Pokémon (listar, buscar, ficha, crear, editar, eliminar). El controlador NO tiene lógica: valida la entrada
 * HTTP y delega en PokemonService.
 */
@RestController
@RequestMapping("/api")
public class PokemonController {

    private final PokemonService servicio;

    public PokemonController(PokemonService servicio) {
        this.servicio = servicio;
    }

    /**
     * Listado con búsqueda y filtros:
     * GET /api/pokemon?q=char&regiones=1,7&tipo=10&genero=Ambos&ataque=53&pagina=1&limite=24
     * "regiones" acepta varias separadas por coma (consulta multirregión).
     */
    @GetMapping("/pokemon")
    public PaginaDto<PokemonResumenDto> listar(@RequestParam(required = false) String q,
                                               @RequestParam(required = false) List<Short> regiones,
                                               @RequestParam(required = false) Short tipo,
                                               @RequestParam(required = false) String genero,
                                               @RequestParam(required = false) Integer ataque,
                                               @RequestParam(defaultValue = "1") int pagina,
                                               @RequestParam(defaultValue = "24") int limite) {
        return servicio.listar(new FiltroPokemon(q, regiones, tipo, genero, ataque, pagina, limite));
    }

    /** Búsqueda rápida: GET /api/pokemon/buscar?q=pika */
    @GetMapping("/pokemon/buscar")
    public List<PokemonResumenDto> buscar(@RequestParam(defaultValue = "") String q) {
        return servicio.buscar(q);
    }

    /** Ficha completa: GET /api/pokemon/25 */
    @GetMapping("/pokemon/{numero}")
    public FichaPokemonDto ficha(@PathVariable int numero) {
        return servicio.ficha(numero);
    }

    /** CREAR: POST /api/pokemon */
    @PostMapping("/pokemon")
    public ResponseEntity<Map<String, Object>> registrar(@Valid @RequestBody RegistroPokemonRequest req) {
        Long id = servicio.registrarPokemon(req);
        return ResponseEntity.status(HttpStatus.CREATED).body(Map.of(
                "mensaje", "Pokémon #" + req.numeroNacional() + " registrado.",
                "id_pokemon", id));
    }

    /** EDITAR: PUT /api/pokemon/25 (el número nacional no se cambia). */
    @PutMapping("/pokemon/{numero}")
    public Map<String, String> actualizar(@PathVariable int numero, @Valid @RequestBody RegistroPokemonRequest req) {
        servicio.actualizarPokemon(numero, req);
        return Map.of("mensaje", "Pokémon #" + numero + " actualizado.");
    }

    /**
     * ELIMINAR: DELETE /api/pokemon/25
     * La confirmación se pide en Angular ANTES de llamar este endpoint; en
     * la base de datos, el trigger de auditoría registra el borrado.
     */
    @DeleteMapping("/pokemon/{numero}")
    public Map<String, String> eliminar(@PathVariable int numero) {
        return Map.of("mensaje", "Se eliminó: " + servicio.eliminarPokemon(numero));
    }

    /** Significado de un nombre: POST /api/significados */
    @PostMapping("/significados")
    public ResponseEntity<Map<String, String>> registrarSignificado(@Valid @RequestBody RegistroSignificadoRequest req) {
        servicio.registrarSignificado(req);
        return ResponseEntity.status(HttpStatus.CREATED).body(Map.of("mensaje", "Significado guardado."));
    }
}
