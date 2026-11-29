package co.edu.unbosque.pokedex.dto;

import java.util.List;

/** Región con sus Pokédex regionales y subregiones (RQ-17, RQ-18, RQ-19). */
public record RegionDto(Short idRegion, String nombreRegion, List<PokedexRegionalDto> pokedex, List<SubregionDto> subregiones) { }
