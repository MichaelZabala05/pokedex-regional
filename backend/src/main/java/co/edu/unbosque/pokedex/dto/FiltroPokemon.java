package co.edu.unbosque.pokedex.dto;

import java.util.List;

/**
 * Filtros del listado (sección 3 del documento): búsqueda por nombre o
 * número, varias regiones a la vez, tipo, género y ataque.
 * Cualquier campo en null significa "sin filtro".
 */
public record FiltroPokemon(
        String texto,
        List<Short> regiones,
        Short idTipo,
        String genero,
        Integer idAtaque,
        int pagina,
        int limite) { }
