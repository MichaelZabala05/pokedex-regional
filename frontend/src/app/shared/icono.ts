// Íconos de la navegación dibujados en SVG (trazo simple, toman el color del texto).
import { Component, computed, input } from '@angular/core';

const TRAZOS: Record<string, string> = {
  pokedex: 'M4 5h7a2 2 0 0 1 2 2v12a2 2 0 0 0-2-2H4z M20 5h-7a2 2 0 0 0-2 2v12a2 2 0 0 1 2-2h7z',
  tipos: 'M12 3c3 4 6 6.5 6 10.5A6 6 0 0 1 6 13.5C6 10 8 8 9 6c.5 2 1.5 3 3 3.5C12 7 12 5 12 3z',
  ataques: 'M13 3 5 14h6l-1 7 8-11h-6z',
  regiones: 'M3 6l6-2 6 2 6-2v14l-6 2-6-2-6 2z M9 4v14 M15 6v14',
  estadisticas: 'M4 20V10 M10 20V4 M16 20v-7 M22 20H2',
  registrar: 'M12 5v14 M5 12h14',
};

@Component({
  selector: 'app-icono',
  template: `
    <svg viewBox="0 0 24 24" width="22" height="22" fill="none" stroke="currentColor" stroke-width="1.8"
         stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
      <path [attr.d]="trazo()" />
    </svg>`,
  styles: `:host { display: inline-flex; }`,
})
export class Icono {
  nombre = input.required<string>();
  trazo = computed(() => TRAZOS[this.nombre()] ?? '');
}
