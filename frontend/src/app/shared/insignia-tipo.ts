// RQ-9: insignia de tipo. El principal va en color sólido y el secundario
// lleva rayas suaves para diferenciarlo; en la ficha además dice cuál es cuál.
import { Component, computed, input } from '@angular/core';
import { colorTipo } from '../core/colores-tipo';

@Component({
  selector: 'app-insignia-tipo',
  styles: `:host { display: inline-flex; font-size: inherit; } .tipo { font-size: 1em; }`,
  template: `
    <span class="tipo" [class.secundario]="posicion() === 2" [style.background-color]="color()"
          [attr.title]="posicion() === 2 ? 'Tipo secundario' : 'Tipo principal'">
      {{ nombre() }}
      @if (mostrarPosicion()) { <small>{{ posicion() === 1 ? 'principal' : 'secundario' }}</small> }
    </span>`,
})
export class InsigniaTipo {
  nombre = input.required<string>();
  posicion = input<1 | 2>(1);
  mostrarPosicion = input(false);
  color = computed(() => colorTipo(this.nombre()));
}
