// RQ-6 y RQ-8: catálogo de tipos y Pokémon de cada tipo (principal o secundario).
import { Component, OnInit, computed, inject, signal } from '@angular/core';
import { ActivatedRoute, Router } from '@angular/router';
import { Api, mensajeError } from '../core/api';
import { PokemonDeTipo, Tipo } from '../core/modelos';
import { colorTipo } from '../core/colores-tipo';
import { TarjetaPokemon } from '../shared/tarjeta-pokemon';

@Component({
  selector: 'app-tipos',
  imports: [TarjetaPokemon],
  template: `
    <div class="contenedor">
      <header class="titulo-seccion"><h1>Tipos</h1><p>Elige un tipo para ver sus Pokémon</p></header>
      @if (error()) { <p class="error">{{ error() }}</p> }

      <section class="tipos" aria-label="Tipos">
        @for (t of tipos(); track t.id_tipo) {
          <button [class.activo]="t.id_tipo === seleccionado()" [attr.aria-pressed]="t.id_tipo === seleccionado()"
                  [style.--c]="color(t.nombre_tipo)" (click)="elegir(t.id_tipo)">
            <strong>{{ t.nombre_tipo }}</strong><span class="numero">{{ t.cantidad }}</span>
          </button>
        }
      </section>

      @if (seleccionado()) {
        <div class="cabecera-lista">
          <h2>{{ nombreSeleccionado() }}</h2>
          <div class="opciones">
            <button [class.activo]="rol() === 'todos'" (click)="rol.set('todos')">Todos <span class="numero">{{ pokemon().length }}</span></button>
            <button [class.activo]="rol() === 'Principal'" (click)="rol.set('Principal')">Como tipo principal</button>
            <button [class.activo]="rol() === 'Secundario'" (click)="rol.set('Secundario')">Como tipo secundario</button>
          </div>
        </div>
        <section class="rejilla">
          @for (p of filtrados(); track p.numero_nacional) {
            <app-tarjeta-pokemon [numero]="p.numero_nacional" [nombre]="p.nombre_latino" [japones]="p.nombre_japones"
              [imagen]="p.imagen_normal" [tipo1]="nombreSeleccionado()" [etiqueta]="p.rol_tipo" />
          }
        </section>
      }
    </div>`,
  styles: `
    .tipos { display: grid; grid-template-columns: repeat(auto-fill, minmax(140px, 1fr)); gap: .5rem; margin-bottom: 2rem; }
    .tipos button {
      display: flex; justify-content: space-between; align-items: center; min-height: 52px;
      border: 0; border-radius: var(--r); padding: .7rem .9rem;
      background: var(--c); color: #fff; font-size: 1rem;
    }
    .tipos button strong { font-family: var(--fuente-titulo); font-weight: 600; }
    .tipos button .numero { font-size: .875rem; opacity: .85; }
    .tipos button:hover { filter: brightness(1.06); }
    .tipos button.activo { box-shadow: 0 0 0 3px var(--pantalla), 0 0 0 6px var(--c); }
    .cabecera-lista { display: flex; align-items: center; justify-content: space-between; gap: .75rem 1rem; flex-wrap: wrap; margin-bottom: 1rem; }
    .cabecera-lista h2 { margin: 0; font-size: 1.75rem; }
  `,
})
export class Tipos implements OnInit {
  private api = inject(Api);
  private ruta = inject(ActivatedRoute);
  private router = inject(Router);

  tipos = signal<Tipo[]>([]);
  pokemon = signal<PokemonDeTipo[]>([]);
  seleccionado = signal<number | null>(null);
  rol = signal<'todos' | 'Principal' | 'Secundario'>('todos');
  error = signal('');
  color = colorTipo;

  filtrados = computed(() => this.rol() === 'todos' ? this.pokemon() : this.pokemon().filter((p) => p.rol_tipo === this.rol()));
  nombreSeleccionado = computed(() => this.tipos().find((t) => t.id_tipo === this.seleccionado())?.nombre_tipo ?? null);

  ngOnInit(): void {
    this.api.tipos().subscribe({ next: (t) => this.tipos.set(t), error: (e) => this.error.set(mensajeError(e)) });
    const id = Number(this.ruta.snapshot.queryParamMap.get('id'));
    if (id) this.elegir(id);
  }

  elegir(id: number): void {
    this.seleccionado.set(id);
    this.rol.set('todos');
    this.router.navigate([], { queryParams: { id }, replaceUrl: true });
    this.api.pokemonDeTipo(id).subscribe({ next: (p) => this.pokemon.set(p), error: (e) => this.error.set(mensajeError(e)) });
  }
}
