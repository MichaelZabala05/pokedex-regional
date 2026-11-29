// Interfaces TypeScript = forma exacta de lo que devuelve la API.
// Cada una corresponde a una vista o tabla de la base de datos.

/** vw_pokemon_resumen */
export interface PokemonResumen {
  id_pokemon: number;
  numero_nacional: number;
  nombre_latino: string;
  nombre_japones: string | null;   // viene de los scripts; un Pokémon nuevo no lo tiene
  nombre_romaji: string | null;
  tipo_principal: string;
  tipo_secundario: string | null;
  nombre_genero: string;
  imagen_normal: string | null;
}

export interface Pagina<T> { pagina: number; limite: number; total: number; datos: T[]; }

/** vw_nombres_significado */
export interface NombreIdioma {
  codigo_idioma: string;
  nombre_idioma: string;
  nombre: string;
  significado: string | null;
  origen_etimologico: string | null;
}

export interface TipoPokemon { id_tipo: number; nombre_tipo: string; posicion_tipo: 1 | 2; }

export interface Imagen { id_imagen: number; id_variante: number; url_imagen: string; formato_imagen: string; }

export interface Variante {
  id_variante: number;
  tipo_color: 'Normal' | 'Shiny';
  disponible: boolean;
  imagenes: Imagen[];
}

export interface Ataque { id_ataque: number; nombre_ataque: string; cantidad_pokemon?: number; }

/** Ataque en la ficha (consulta 3): poder y precisión null = no aplica. */
export interface AtaqueDetalle {
  id_ataque: number; nombre_ataque: string; tipo: string;
  categoria: 'Físico' | 'Especial' | 'Estado'; poder: number | null; precision: number | null;
}

export interface HabilidadPokemon { nombre: string; descripcion: string | null; es_oculta: boolean; }

/** Etapa de la cadena evolutiva (consulta 11, CTE recursiva). */
export interface EtapaEvolucion {
  etapa: number; numero_nacional: number; nombre_latino: string; imagen_normal: string | null;
  evoluciona_de: number | null; metodo: string | null; nivel_minimo: number | null;
}

export interface NumeroRegional {
  id_region: number; nombre_region: string;
  id_pokedex_regional: number; nombre_pokedex: string; numero_regional: number;
}

export interface SubregionPokemon { id_subregion: number; nombre_subregion: string; region_principal: string; }

/** Ficha completa: GET /api/pokemon/:numero */
export interface FichaPokemon extends PokemonResumen {
  altura_m: number;
  peso_kg: number;
  descripcion: string | null;
  nombres: NombreIdioma[];
  tipos: TipoPokemon[];
  variantes: Variante[];
  ataques: AtaqueDetalle[];
  habilidades: HabilidadPokemon[];
  evoluciones: EtapaEvolucion[];
  pokedex_regionales: NumeroRegional[];
  subregiones: SubregionPokemon[];
  anterior: number | null;
  siguiente: number | null;
}

export interface Tipo { id_tipo: number; nombre_tipo: string; cantidad: number; }

export interface PokemonDeTipo {
  numero_nacional: number; nombre_latino: string; nombre_japones: string;
  posicion_tipo: 1 | 2; rol_tipo: 'Principal' | 'Secundario'; imagen_normal: string | null;
}

export interface AtaqueConPokemon extends Ataque { pokemon: PokemonResumen[]; }

export interface PokedexRegional { id_pokedex_regional: number; id_region: number; nombre_pokedex: string; cantidad: number; }
export interface Subregion { id_subregion: number; id_region: number; nombre_subregion: string; cantidad: number; }
export interface Region { id_region: number; nombre_region: string; pokedex: PokedexRegional[]; subregiones: Subregion[]; }

export interface PokemonDeLista {
  numero_nacional: number; nombre_latino: string;
  tipo_principal: string; tipo_secundario: string | null; imagen_normal: string | null;
  numero_regional?: number; nombre_pokedex?: string;
  nombre_subregion?: string; region_principal?: string;
}

export interface Idioma { id_idioma: number; nombre_idioma: string; codigo_idioma: string; }

export interface Genero { id_genero: number; nombre_genero: string; descripcion: string; }

/** Filtros del listado (sección 3 del documento). */
export interface FiltrosPokemon {
  q?: string;
  regiones?: number[];
  tipo?: number | null;
  genero?: string | null;
  ataque?: number | null;
}

/** Cuerpo para crear o editar un Pokémon. */
export interface DatosPokemon {
  numero_nacional: number | null;
  nombre_latino: string;
  tipo_principal: string;
  tipo_secundario: string;
  genero: string;
  altura_m: number | null;
  peso_kg: number | null;
  descripcion: string;
}

/** Fila de auditoria_borrado (la escriben los triggers de la BD). */
export interface Auditoria {
  id_auditoria: number; tabla_afectada: string; id_registro: number;
  detalle: string; usuario: string; fecha_borrado: string;
}

/** Filas genéricas de las consultas avanzadas (columna -> valor). */
export type Fila = Record<string, string | number | null>;

export interface Estadisticas {
  tipos_por_region: Fila[];
  mas_versatiles: Fila[];
  sin_evolucion: Fila[];
  regiones_sin_pokemon: Fila[];
  resumen_por_tipo: Fila[];
  ranking_ataques: Fila[];
}
