package co.edu.unbosque.pokedex.service;

import co.edu.unbosque.pokedex.dto.*;
import co.edu.unbosque.pokedex.entity.*;
import co.edu.unbosque.pokedex.exception.NoEncontradoException;
import co.edu.unbosque.pokedex.exception.SolicitudInvalidaException;
import co.edu.unbosque.pokedex.repository.*;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.text.Collator;
import java.util.Comparator;
import java.util.List;
import java.util.Locale;

/**
 * Lógica de negocio de los Pokémon: listado con filtros, ficha, crear,
 * editar y eliminar.
 *
 * @Transactional(readOnly = true) en la clase: las consultas corren dentro
 * de una transacción de solo lectura, lo que permite recorrer las
 * relaciones LAZY (nombres, tipos, variantes...) mientras se arma el DTO.
 * Los métodos que escriben anulan esa opción con @Transactional.
 */
@Service
@Transactional(readOnly = true)
public class PokemonService {

    /** Orden en que se muestran los nombres en la ficha. */
    private static final List<String> ORDEN_IDIOMAS = List.of("es-419", "ja", "ja-Latn", "en");

    /** Ordena texto en español ignorando tildes. */
    private static final Collator ESPANOL = Collator.getInstance(Locale.of("es"));

    private final PokemonRepository pokemonRepo;
    private final VwPokemonResumenRepository resumenRepo;
    private final TipoRepository tipoRepo;
    private final AtaqueRepository ataqueRepo;
    private final RegionRepository regionRepo;

    public PokemonService(PokemonRepository pokemonRepo, VwPokemonResumenRepository resumenRepo,
                          TipoRepository tipoRepo,
                          AtaqueRepository ataqueRepo, RegionRepository regionRepo) {
        this.pokemonRepo = pokemonRepo;
        this.resumenRepo = resumenRepo;
        this.tipoRepo = tipoRepo;
        this.ataqueRepo = ataqueRepo;
        this.regionRepo = regionRepo;
    }

    // ------------------------------------------------------------------
    // Listado con búsqueda y filtros: varias regiones, tipo, género, ataque.
    // ------------------------------------------------------------------
    public PaginaDto<PokemonResumenDto> listar(FiltroPokemon filtro) {
        if (filtro.texto() != null && filtro.texto().length() > 40) {
            throw new SolicitudInvalidaException("La búsqueda admite máximo 40 caracteres.");
        }
        int pagina = Math.max(filtro.pagina(), 1);
        int limite = Math.min(Math.max(filtro.limite(), 1), 100);
        FiltroPokemon f = new FiltroPokemon(filtro.texto(), filtro.regiones(), filtro.idTipo(),
                filtro.genero(), filtro.idAtaque(), pagina, limite);

        // Se preparan los parámetros de la consulta fija (null = filtro apagado).
        boolean conRegiones = f.regiones() != null && !f.regiones().isEmpty();
        List<Short> regiones = conRegiones ? f.regiones() : List.of((short) 0);   // relleno: IN () vacío no es válido
        String genero = (f.genero() == null || f.genero().isBlank()) ? null : f.genero().trim();
        Integer numero = null;
        String patron = null;
        if (f.texto() != null && !f.texto().isBlank()) {
            String t = f.texto().trim();
            String sinNumeral = t.startsWith("#") ? t.substring(1) : t;
            if (sinNumeral.matches("\\d{1,4}")) {
                numero = Integer.valueOf(sinNumeral);       // búsqueda por número exacto
            } else {
                patron = "%" + t + "%";                     // búsqueda parcial por nombre
            }
        }

        long total = resumenRepo.contar(conRegiones, regiones, f.idTipo(), genero, f.idAtaque(), numero, patron);
        List<PokemonResumenDto> datos = resumenRepo.filtrar(conRegiones, regiones, f.idTipo(), genero,
                        f.idAtaque(), numero, patron, limite, (pagina - 1) * limite)
                .stream().map(PokemonResumenDto::de).toList();
        return new PaginaDto<>(pagina, limite, total, datos);
    }

    /** Búsqueda rápida (se mantiene por compatibilidad): primeros 50 resultados. */
    public List<PokemonResumenDto> buscar(String texto) {
        String q = texto == null ? "" : texto.trim();
        if (q.isEmpty()) {
            throw new SolicitudInvalidaException("Escriba un nombre o un número.");
        }
        return listar(new FiltroPokemon(q, null, null, null, null, 1, 50)).datos();
    }

    // ------------------------------------------------------------------
    // Ficha completa del Pokémon
    // ------------------------------------------------------------------
    public FichaPokemonDto ficha(int numero) {
        VwPokemonResumen r = resumenRepo.buscarPorNumero(numero)
                .orElseThrow(() -> new NoEncontradoException("No existe el Pokémon #" + numero + "."));
        Pokemon p = pokemonRepo.buscarPorId(r.getIdPokemon())
                .orElseThrow(() -> new NoEncontradoException("No existe el Pokémon #" + numero + "."));

        List<NombreIdiomaDto> nombres = p.getNombres().stream()
                .sorted(Comparator.comparingInt((NombrePokemon n) -> ordenIdioma(n.getIdioma().getCodigo())))
                .map(n -> {
                    SignificadoNombre s = n.getSignificado();
                    return new NombreIdiomaDto(
                            n.getIdioma().getCodigo(), n.getIdioma().getNombre(), n.getNombre(),
                            s == null ? null : s.getSignificado(),
                            s == null ? null : s.getOrigenEtimologico());
                })
                .toList();

        List<TipoPokemonDto> tipos = p.getTipos().stream()
                .map(t -> new TipoPokemonDto(t.getTipo().getId(), t.getTipo().getNombre(), t.getPosicion()))
                .toList();

        // Normal primero, luego Shiny. Cada variante lleva SUS imágenes.
        List<VarianteDto> variantes = p.getVariantes().stream()
                .sorted(Comparator.comparingInt((VarianteColor v) -> "Normal".equals(v.getTipoColor()) ? 0 : 1))
                .map(v -> new VarianteDto(
                        v.getId(), v.getTipoColor(), Boolean.TRUE.equals(v.getDisponible()),
                        v.getImagenes().stream()
                                .map(i -> new ImagenDto(i.getId(), v.getId(), i.getUrl(), i.getFormato()))
                                .toList()))
                .toList();

        // Habilidades: primero las normales, luego la oculta
        List<HabilidadPokemonDto> habilidades = p.getHabilidades().stream()
                .sorted(Comparator.comparing((PokemonHabilidad h) -> Boolean.TRUE.equals(h.getEsOculta()))
                        .thenComparing(h -> h.getHabilidad().getNombre(), ESPANOL))
                .map(h -> new HabilidadPokemonDto(h.getHabilidad().getNombre(),
                        h.getHabilidad().getDescripcion(), Boolean.TRUE.equals(h.getEsOculta())))
                .toList();

        List<NumeroRegionalDto> pokedex = p.getPokedexRegionales().stream()
                .sorted(Comparator
                        .comparing((PokemonPokedexRegional x) -> x.getPokedexRegional().getRegion().getId())
                        .thenComparing(x -> x.getPokedexRegional().getId()))
                .map(x -> new NumeroRegionalDto(
                        x.getPokedexRegional().getRegion().getId(),
                        x.getPokedexRegional().getRegion().getNombre(),
                        x.getPokedexRegional().getId(),
                        x.getPokedexRegional().getNombre(),
                        x.getNumeroRegional()))
                .toList();

        List<SubregionPokemonDto> subregiones = p.getSubregiones().stream()
                .sorted(Comparator.comparing(Subregion::getNombre, ESPANOL))
                .map(s -> new SubregionPokemonDto(s.getId(), s.getNombre(), s.getRegion().getNombre()))
                .toList();

        return new FichaPokemonDto(
                r.getIdPokemon(), r.getNumeroNacional(), r.getNombreLatino(), r.getNombreJapones(),
                r.getNombreRomaji(), r.getTipoPrincipal(), r.getTipoSecundario(), r.getImagenNormal(),
                p.getGenero().getNombre(), p.getAlturaM(), p.getPesoKg(), p.getDescripcion(),
                nombres, tipos, variantes,
                ataqueRepo.ataquesDePokemon(numero).stream()      // consulta 3 (JOIN + ORDER BY poder)
                        .map(a -> new AtaqueDetalleDto(a.getIdAtaque(), a.getNombreAtaque(), a.getTipo(),
                                a.getCategoria(), a.getPoder(), a.getPrecisionAtaque()))
                        .toList(),
                habilidades,
                pokemonRepo.cadenaEvolutiva(numero).stream()      // consulta 11 (CTE recursiva)
                        .map(e -> new EtapaEvolucionDto(e.getEtapa(), e.getNumeroNacional(), e.getNombreLatino(),
                                e.getImagenNormal(), e.getEvolucionaDe(), e.getMetodo(), e.getNivelMinimo()))
                        .toList(),
                pokedex, subregiones,
                pokemonRepo.anterior(numero), pokemonRepo.siguiente(numero));
    }

    // ------------------------------------------------------------------
    // CREAR / EDITAR / ELIMINAR: cada uno llama a su procedimiento
    // almacenado mediante un @Query del PokemonRepository. La transacción
    // con COMMIT y ROLLBACK está dentro de MySQL.
    // ------------------------------------------------------------------
    @Transactional
    public Long registrarPokemon(RegistroPokemonRequest req) {
        if (req.numeroNacional() == null) {
            throw new SolicitudInvalidaException("El número nacional es obligatorio.");
        }
        return pokemonRepo.registrar(req.numeroNacional(), req.nombreLatino().trim(),
                req.tipoPrincipal().trim(), textoOVacio(req.tipoSecundario()), req.genero().trim(),
                req.alturaM(), req.pesoKg(), textoOVacio(req.descripcion()));
    }

    /** El número nacional viene de la URL y no se puede cambiar. */
    @Transactional
    public void actualizarPokemon(int numero, RegistroPokemonRequest req) {
        pokemonRepo.actualizar(numero, req.nombreLatino().trim(),
                req.tipoPrincipal().trim(), textoOVacio(req.tipoSecundario()), req.genero().trim(),
                req.alturaM(), req.pesoKg(), textoOVacio(req.descripcion()));
    }

    /**
     * El trigger trg_pokemon_bd_auditoria registra el borrado en
     * auditoria_borrado y el ON DELETE CASCADE borra sus datos dependientes.
     * Devuelve el texto de lo que se eliminó.
     */
    @Transactional
    public String eliminarPokemon(int numero) {
        String detalle = pokemonRepo.eliminar(numero);
        return detalle == null ? "Pokémon #" + numero + " eliminado." : detalle;
    }

    /** Significado de un nombre (1:1). */
    @Transactional
    public void registrarSignificado(RegistroSignificadoRequest req) {
        pokemonRepo.registrarSignificado(req.numeroNacional(), req.codigoIdioma().trim(),
                req.significado().trim(), textoOVacio(req.origenEtimologico()));
    }

    /** Cifras del índice de la portada. */
    public ResumenDto resumen() {
        return new ResumenDto(pokemonRepo.contar(), tipoRepo.contar(), ataqueRepo.contar(), regionRepo.contar());
    }

    /** GET /api/salud: comprueba la conexión con MySQL. */
    public void ping() {
        pokemonRepo.ping();
    }

    private static int ordenIdioma(String codigo) {
        int i = ORDEN_IDIOMAS.indexOf(codigo);
        return i < 0 ? ORDEN_IDIOMAS.size() : i;
    }

    private static String textoOVacio(String s) {
        return s == null ? "" : s.trim();
    }
}
