package co.edu.unbosque.pokedex.dto;

/** Ataque en la ficha: nombre, tipo, categoría, poder y precisión (poder/precisión pueden ser null). */
public record AtaqueDetalleDto(
        Integer idAtaque,
        String nombreAtaque,
        String tipo,
        String categoria,
        Integer poder,
        Integer precision) { }
