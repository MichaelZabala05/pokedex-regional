package co.edu.unbosque.pokedex.service;

import co.edu.unbosque.pokedex.repository.EstadisticaRepository;
import co.edu.unbosque.pokedex.repository.fila.PokemonCompartidoFila;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

/**
 * Página de Estadísticas: muestra en la aplicación las consultas avanzadas
 * del documento (5, 6, 7, 8, 9, 10 y 12). Cada una es un @Query del
 * EstadisticaRepository.
 */
@Service
@Transactional(readOnly = true)
public class EstadisticaService {

    private final EstadisticaRepository estadisticas;

    public EstadisticaService(EstadisticaRepository estadisticas) {
        this.estadisticas = estadisticas;
    }

    /** Todas las estadísticas en una sola respuesta (una sección por consulta). */
    public Map<String, Object> todas(int minimoPorTipo, int topAtaques) {
        Map<String, Object> r = new LinkedHashMap<>();
        r.put("tipos_por_region", estadisticas.tiposPorRegion(Math.max(minimoPorTipo, 0)));          // consulta 5
        r.put("mas_versatiles", estadisticas.masVersatiles());                                        // consulta 6
        r.put("sin_evolucion", estadisticas.sinEvolucion());                                          // consulta 7
        r.put("regiones_sin_pokemon", estadisticas.regionesSinPokemon());                             // consulta 8
        r.put("resumen_por_tipo", estadisticas.resumenPorTipo());                                     // consulta 9
        r.put("ranking_ataques", estadisticas.rankingAtaques(Math.min(Math.max(topAtaques, 1), 10))); // consulta 12
        return r;
    }

    /** Consulta 10: Pokémon que están en dos regiones a la vez. */
    public List<PokemonCompartidoFila> compartidos(short region1, short region2) {
        return estadisticas.compartidos(region1, region2);
    }
}
