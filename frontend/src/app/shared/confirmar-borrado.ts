// Alerta de confirmación ANTES de borrar (sección 3 y 8.3 del documento).
// Dice exactamente QUÉ se va a eliminar (y qué datos dependientes se
// borran en cascada). El botón por defecto es "Cancelar": borrar exige un
// clic explícito en el botón rojo.
import { Component, ElementRef, HostListener, afterNextRender, inject, input, output } from '@angular/core';

@Component({
  selector: 'app-confirmar-borrado',
  template: `
    <div class="fondo" (click)="cancelar.emit()"></div>
    <section class="dialogo" role="alertdialog" aria-modal="true"
             aria-labelledby="titulo-confirmar" aria-describedby="mensaje-confirmar">
      <header>
        <span class="icono" aria-hidden="true">!</span>
        <h2 id="titulo-confirmar">{{ titulo() }}</h2>
      </header>
      <p id="mensaje-confirmar" class="mensaje">{{ mensaje() }}</p>
      @if (detalles().length) {
        <p class="sub">Junto con el Pokémon se borra:</p>
        <ul>
          @for (d of detalles(); track d) { <li>{{ d }}</li> }
        </ul>
      }
      <p class="aviso">Esta acción no se puede deshacer.</p>
      <footer>
        <button class="boton secundario cancelar" (click)="cancelar.emit()">Cancelar</button>
        <button class="boton peligro" (click)="confirmar.emit()" [disabled]="ocupado()">
          {{ ocupado() ? 'Eliminando…' : textoBoton() }}
        </button>
      </footer>
    </section>`,
  styles: `
    :host { position: fixed; inset: 0; z-index: 100; display: grid; place-items: center; padding: 16px; }
    .fondo { position: absolute; inset: 0; background: rgba(23, 33, 43, .55); }
    .dialogo { position: relative; width: min(460px, 100%); background: var(--superficie); border-radius: var(--r-grande);
      box-shadow: 0 30px 70px rgba(0, 0, 0, .35); overflow: hidden; animation: entrar .18s ease-out; }
    header { display: flex; align-items: center; gap: .75rem; padding: 1.1rem 1.25rem 0; }
    .icono { width: 36px; height: 36px; flex: none; border-radius: 50%; display: grid; place-items: center;
      background: #fdecea; color: var(--peligro); font-family: var(--fuente-titulo); font-weight: 700; font-size: 1.25rem; }
    h2 { margin: 0; font-size: 1.25rem; }
    .mensaje { margin: .9rem 1.25rem .5rem; font-size: 1.0625rem; font-weight: 600; }
    .sub { margin: .75rem 1.25rem .25rem; color: var(--tinta-2); font-size: .9375rem; }
    ul { margin: 0 1.25rem; padding-left: 1.2rem; font-size: .9375rem; }
    li { padding: .1rem 0; }
    .aviso { margin: 1rem 1.25rem 0; font-size: .875rem; color: var(--tinta-2); }
    footer { display: flex; justify-content: flex-end; gap: .5rem; padding: 1.1rem 1.25rem 1.25rem; flex-wrap: wrap; }
    .peligro { background: var(--peligro); }
    .peligro:hover { background: #8c1d18; }
    @keyframes entrar { from { opacity: 0; transform: translateY(8px); } }
  `,
})
export class ConfirmarBorrado {
  titulo = input('Confirmar eliminación');
  mensaje = input.required<string>();
  detalles = input<string[]>([]);
  textoBoton = input('Sí, eliminar');
  ocupado = input(false);

  confirmar = output<void>();
  cancelar = output<void>();

  private host = inject(ElementRef<HTMLElement>);

  constructor() {
    // El foco empieza en "Cancelar": un Enter accidental no borra nada.
    afterNextRender(() => this.host.nativeElement.querySelector('.cancelar')?.focus());
  }

  @HostListener('document:keydown.escape')
  alPresionarEscape(): void {
    this.cancelar.emit();
  }
}
