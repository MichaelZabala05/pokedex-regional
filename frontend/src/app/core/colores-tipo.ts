// RQ-9: el color de cada tipo es PRESENTACIÓN, por eso vive en la interfaz
// y no en la tabla `tipo`. La BD solo guarda el nombre del tipo.
export const COLORES_TIPO: Record<string, string> = {
  'Normal': '#9a9a6e',
  'Fuego': '#e8622b',
  'Agua': '#4a86e8',
  'Planta': '#5aa83b',
  'Eléctrico': '#e8b51c',
  'Hielo': '#5fc3c4',
  'Lucha': '#b8332b',
  'Veneno': '#9a3f9a',
  'Tierra': '#c99b4a',
  'Volador': '#8f7fe6',
  'Psíquico': '#e8507e',
  'Bicho': '#93a81f',
  'Roca': '#b09a3e',
  'Fantasma': '#6a5797',
  'Dragón': '#6237e8',
  'Siniestro': '#5c4a3e',
  'Acero': '#8f8fb0',
  'Hada': '#d97aa8',
};

export function colorTipo(nombre: string | null | undefined): string {
  return (nombre && COLORES_TIPO[nombre]) || '#888';
}

/** Rellena con ceros: 25 -> "025" (formato clásico de la Pokédex). */
export function formatoNumero(n: number | null | undefined, digitos = 4): string {
  return n === null || n === undefined ? '----' : String(n).padStart(digitos, '0');
}
