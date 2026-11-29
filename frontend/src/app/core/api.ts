// Servicio único de acceso a la API. Los componentes nunca arman URLs:
// si cambia el backend, solo se toca este archivo.
import { Injectable, inject } from '@angular/core';
import { HttpClient, HttpParams } from '@angular/common/http';
import { Observable } from 'rxjs';
import { API_URL } from './config';
import {
  AtaqueConPokemon, Ataque, Auditoria, DatosPokemon, Estadisticas, FichaPokemon, Fila,
  FiltrosPokemon, Genero, Idioma, Pagina, PokemonDeLista, PokemonDeTipo, PokemonResumen,
  Region, Tipo,
} from './modelos';

@Injectable({ providedIn: 'root' })
export class Api {
  private http = inject(HttpClient);

  /**
   * Listado con búsqueda y filtros. Solo se envían los filtros elegidos.
   * "regiones" viaja como lista separada por comas: regiones=1,7.
   */
  listar(pagina: number, filtros: FiltrosPokemon = {}, limite = 24): Observable<Pagina<PokemonResumen>> {
    let params = new HttpParams().set('pagina', pagina).set('limite', limite);
    if (filtros.q?.trim()) params = params.set('q', filtros.q.trim());
    if (filtros.regiones?.length) params = params.set('regiones', filtros.regiones.join(','));
    if (filtros.tipo) params = params.set('tipo', filtros.tipo);
    if (filtros.genero) params = params.set('genero', filtros.genero);
    if (filtros.ataque) params = params.set('ataque', filtros.ataque);
    return this.http.get<Pagina<PokemonResumen>>(`${API_URL}/pokemon`, { params });
  }

  buscar(texto: string): Observable<PokemonResumen[]> {
    // HttpParams codifica el texto (katakana, espacios, comillas) de forma segura
    return this.http.get<PokemonResumen[]>(`${API_URL}/pokemon/buscar`, { params: { q: texto } });
  }

  ficha(numero: number): Observable<FichaPokemon> {
    return this.http.get<FichaPokemon>(`${API_URL}/pokemon/${numero}`);
  }

  tipos(): Observable<Tipo[]> { return this.http.get<Tipo[]>(`${API_URL}/tipos`); }

  pokemonDeTipo(idTipo: number): Observable<PokemonDeTipo[]> {
    return this.http.get<PokemonDeTipo[]>(`${API_URL}/tipos/${idTipo}/pokemon`);
  }

  ataques(texto: string): Observable<Ataque[]> {
    return this.http.get<Ataque[]>(`${API_URL}/ataques`, { params: { q: texto } });
  }

  pokemonDeAtaque(idAtaque: number): Observable<AtaqueConPokemon> {
    return this.http.get<AtaqueConPokemon>(`${API_URL}/ataques/${idAtaque}/pokemon`);
  }

  regiones(): Observable<Region[]> { return this.http.get<Region[]>(`${API_URL}/regiones`); }

  pokemonDePokedex(id: number): Observable<PokemonDeLista[]> {
    return this.http.get<PokemonDeLista[]>(`${API_URL}/pokedex/${id}/pokemon`);
  }

  pokemonDeSubregion(id: number): Observable<PokemonDeLista[]> {
    return this.http.get<PokemonDeLista[]>(`${API_URL}/subregiones/${id}/pokemon`);
  }

  resumen(): Observable<{ pokemon: number; tipos: number; ataques: number; regiones: number }> {
    return this.http.get<{ pokemon: number; tipos: number; ataques: number; regiones: number }>(`${API_URL}/resumen`);
  }

  idiomas(): Observable<Idioma[]> { return this.http.get<Idioma[]>(`${API_URL}/idiomas`); }

  generos(): Observable<Genero[]> { return this.http.get<Genero[]>(`${API_URL}/generos`); }

  crearPokemon(datos: DatosPokemon): Observable<{ mensaje: string }> {
    return this.http.post<{ mensaje: string }>(`${API_URL}/pokemon`, datos);
  }

  editarPokemon(numero: number, datos: DatosPokemon): Observable<{ mensaje: string }> {
    return this.http.put<{ mensaje: string }>(`${API_URL}/pokemon/${numero}`, datos);
  }

  /** Solo se llama DESPUÉS de que el usuario confirma en el diálogo. */
  eliminarPokemon(numero: number): Observable<{ mensaje: string }> {
    return this.http.delete<{ mensaje: string }>(`${API_URL}/pokemon/${numero}`);
  }

  auditoria(): Observable<Auditoria[]> { return this.http.get<Auditoria[]>(`${API_URL}/auditoria`); }

  estadisticas(minimo = 30, top = 3): Observable<Estadisticas> {
    return this.http.get<Estadisticas>(`${API_URL}/estadisticas`, { params: { minimo, top } });
  }

  compartidos(region1: number, region2: number): Observable<Fila[]> {
    return this.http.get<Fila[]>(`${API_URL}/estadisticas/compartidos`, { params: { region1, region2 } });
  }

  registrarSignificado(datos: object): Observable<{ mensaje: string }> {
    return this.http.post<{ mensaje: string }>(`${API_URL}/significados`, datos);
  }
}

/** Convierte el error HTTP en un mensaje legible para el usuario. */
export function mensajeError(e: unknown): string {
  const err = e as { error?: { error?: string }; status?: number };
  if (err?.status === 0) return 'No se pudo conectar con el servidor. Revisa que el back esté encendido en el puerto 3000.';
  return err?.error?.error ?? 'Ocurrió un error inesperado.';
}
