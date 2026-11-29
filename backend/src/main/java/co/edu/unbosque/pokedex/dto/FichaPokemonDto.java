package co.edu.unbosque.pokedex.dto;

import java.math.BigDecimal;
import java.util.List;

/** Ficha completa de un Pokémon: GET /api/pokemon/{numero}. */
public record FichaPokemonDto(
        Long idPokemon,
        Integer numeroNacional,
        String nombreLatino,
        String nombreJapones,
        String nombreRomaji,
        String tipoPrincipal,
        String tipoSecundario,
        String imagenNormal,
        String nombreGenero,
        BigDecimal alturaM,
        BigDecimal pesoKg,
        String descripcion,
        List<NombreIdiomaDto> nombres,
        List<TipoPokemonDto> tipos,
        List<VarianteDto> variantes,
        List<AtaqueDetalleDto> ataques,
        List<HabilidadPokemonDto> habilidades,
        List<EtapaEvolucionDto> evoluciones,
        List<NumeroRegionalDto> pokedexRegionales,
        List<SubregionPokemonDto> subregiones,
        Integer anterior,
        Integer siguiente) { }
