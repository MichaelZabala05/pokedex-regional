package co.edu.unbosque.pokedex.service;

import co.edu.unbosque.pokedex.dto.*;
import co.edu.unbosque.pokedex.entity.PokedexRegional;
import co.edu.unbosque.pokedex.entity.Subregion;
import co.edu.unbosque.pokedex.entity.VwPokemonResumen;
import co.edu.unbosque.pokedex.repository.PokedexRegionalRepository;
import co.edu.unbosque.pokedex.repository.RegionRepository;
import co.edu.unbosque.pokedex.repository.SubregionRepository;
import co.edu.unbosque.pokedex.repository.VwPokemonResumenRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.Optional;

/** Regiones, Pokédex regionales y subregiones (RQ-17 a RQ-22). */
@Service
@Transactional(readOnly = true)
public class RegionService {

    private final RegionRepository regionRepo;
    private final PokedexRegionalRepository pokedexRepo;
    private final SubregionRepository subregionRepo;
    private final VwPokemonResumenRepository resumenRepo;

    public RegionService(RegionRepository regionRepo, PokedexRegionalRepository pokedexRepo,
                         SubregionRepository subregionRepo, VwPokemonResumenRepository resumenRepo) {
        this.regionRepo = regionRepo;
        this.pokedexRepo = pokedexRepo;
        this.subregionRepo = subregionRepo;
        this.resumenRepo = resumenRepo;
    }

    /** RQ-17, RQ-18, RQ-19: cada región con sus Pokédex y subregiones (y cuántos Pokémon tiene cada una). */
    public List<RegionDto> regiones() {
        List<PokedexRegionalDto> pokedex = pokedexRepo.listarConConteo();
        List<SubregionDto> subregiones = subregionRepo.listarConConteo();

        return regionRepo.listarTodas().stream()
                .map(rg -> new RegionDto(
                        rg.getId(),
                        rg.getNombre(),
                        pokedex.stream().filter(p -> p.idRegion().equals(rg.getId())).toList(),
                        subregiones.stream().filter(s -> s.idRegion().equals(rg.getId())).toList()))
                .toList();
    }

    /** RQ-21: Pokémon de una Pokédex regional, con número regional y nacional. */
    public List<PokemonDeListaDto> pokemonDePokedex(Integer idPokedex) {
        Optional<PokedexRegional> pd = pokedexRepo.buscarPorId(idPokedex);
        if (pd.isEmpty()) {
            return List.of();
        }
        String nombrePokedex = pd.get().getNombre();
        String nombreRegion = pd.get().getRegion().getNombre();

        return resumenRepo.pokemonDePokedex(idPokedex).stream()
                .map(fila -> PokemonDeListaDto.dePokedex(
                        nombreRegion, nombrePokedex,
                        ((Number) fila[0]).intValue(),
                        (VwPokemonResumen) fila[1]))
                .toList();
    }

    /** RQ-22: Pokémon de una subregión, con su región principal. */
    public List<PokemonDeListaDto> pokemonDeSubregion(Integer idSubregion) {
        Optional<Subregion> sub = subregionRepo.buscarPorId(idSubregion);
        if (sub.isEmpty()) {
            return List.of();
        }
        String nombreSubregion = sub.get().getNombre();
        String regionPrincipal = sub.get().getRegion().getNombre();

        return resumenRepo.pokemonDeSubregion(idSubregion).stream()
                .map(r -> PokemonDeListaDto.deSubregion(nombreSubregion, regionPrincipal, r))
                .toList();
    }
}
