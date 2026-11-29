package co.edu.unbosque.pokedex.controller;

import co.edu.unbosque.pokedex.repository.fila.PokemonCompartidoFila;
import co.edu.unbosque.pokedex.service.EstadisticaService;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;
import java.util.Map;

/** Endpoints de la página de Estadísticas (consultas avanzadas del documento). */
@RestController
@RequestMapping("/api/estadisticas")
public class EstadisticaController {

    private final EstadisticaService servicio;

    public EstadisticaController(EstadisticaService servicio) {
        this.servicio = servicio;
    }

    /** GET /api/estadisticas?minimo=30&top=3 */
    @GetMapping
    public Map<String, Object> todas(@RequestParam(defaultValue = "30") int minimo,
                                     @RequestParam(defaultValue = "3") int top) {
        return servicio.todas(minimo, top);
    }

    /** GET /api/estadisticas/compartidos?region1=1&region2=2 (consulta 10, INTERSECT) */
    @GetMapping("/compartidos")
    public List<PokemonCompartidoFila> compartidos(@RequestParam short region1, @RequestParam short region2) {
        return servicio.compartidos(region1, region2);
    }
}
