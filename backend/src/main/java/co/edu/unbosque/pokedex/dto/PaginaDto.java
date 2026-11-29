package co.edu.unbosque.pokedex.dto;

import java.util.List;

/** Respuesta paginada del listado de la Pokédex Regional. */
public record PaginaDto<T>(int pagina, int limite, long total, List<T> datos) { }
