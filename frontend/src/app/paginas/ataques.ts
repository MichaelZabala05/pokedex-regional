// RQ-10 y RQ-13: buscar un ataque y ver qué Pokémon lo aprenden.
import { Component, DestroyRef, OnInit, inject, signal } from '@angular/core';
import { takeUntilDestroyed } from '@angular/core/rxjs-interop';
import { ActivatedRoute, Router } from '@angular/router';
import { Subject, debounceTime, distinctUntilChanged, switchMap } from 'rxjs';
import { Api, mensajeError } from '../core/api';
import { Ataque, AtaqueConPokemon } from '../core/modelos';
import { TarjetaPokemon } from '../shared/tarjeta-pokemon';

@Component({
  selector: 'app-ataques',
  imports: [TarjetaPokemon],
  template: `
    <div class="contenedor">
      <header class="titulo-seccion"><h1>Ataques</h1><p>Busca un ataque y mira qué Pokémon lo aprenden</p></header>
      @if (error()) { <p class="error">{{ error() }}</p> }

      <div class="disposicion">
        <aside class="panel lista">
          <input class="campo" type="search" placeholder="Lanzallamas, Surf, Rayo…" maxlength="50"
                 (input)="buscar$.next($any($event.target).value)" aria-label="Buscar ataque">
          <ul>
            @for (a of ataques(); track a.id_ataque) {
              <li><button [class.activo]="a.id_ataque === detalle()?.id_ataque" (click)="elegir(a.id_ataque)">
                <span>{{ a.nombre_ataque }}</span> <span class="numero">{{ a.cantidad_pokemon }}</span></button></li>
            } @empty { <li class="vacio">No hay ataques con ese nombre.</li> }
          </ul>
        </aside>

        <section>
          @if (detalle(); as d) {
            <div class="cabecera-lista">
              <h2>{{ d.nombre_ataque }}</h2>
              <p><span class="numero">{{ d.pokemon.length }}</span> Pokémon lo aprenden</p>
            </div>
            <div class="rejilla">
              @for (p of d.pokemon; track p.numero_nacional) {
                <app-tarjeta-pokemon [numero]="p.numero_nacional" [nombre]="p.nombre_latino" [japones]="p.nombre_japones"
                  [imagen]="p.imagen_normal" [tipo1]="p.tipo_principal" [tipo2]="p.tipo_secundario" />
              }
            </div>
          } @else {
            <div class="sin-eleccion">
              <p>Elige un ataque de la lista para ver quién lo aprende.</p>
            </div>
          }
        </section>
      </div>
    </div>`,
  styles: `
    .disposicion { display: grid; grid-template-columns: 300px minmax(0, 1fr); gap: 1.25rem; align-items: start; }
    .lista { position: sticky; top: 76px; padding: .9rem; }
    .lista ul { list-style: none; padding: 0; margin: .6rem 0 0; max-height: 62vh; overflow-y: auto; }
    .lista button { width: 100%; display: flex; justify-content: space-between; gap: .5rem; min-height: 40px;
      border: 0; background: transparent; padding: .45rem .6rem; border-radius: 8px; text-align: left; color: var(--tinta); font-size: .9375rem; }
    .lista button .numero { color: var(--tinta-2); font-size: .8125rem; }
    .lista button:hover { background: var(--superficie-2); }
    .lista button.activo { background: var(--grafito); color: #fff; }
    .lista button.activo .numero { color: rgba(255,255,255,.75); }
    .vacio { color: var(--tinta-2); padding: .5rem; }
    .cabecera-lista { display: flex; align-items: baseline; gap: .5rem 1rem; flex-wrap: wrap; margin-bottom: 1rem; }
    .cabecera-lista h2 { margin: 0; font-size: 1.75rem; }
    .cabecera-lista p { margin: 0; color: var(--tinta-2); }
    .sin-eleccion { display: grid; place-items: center; min-height: 260px; border: 2px dashed var(--borde); border-radius: var(--r-grande);
      color: var(--tinta-2); text-align: center; padding: 1rem; }
    @media (max-width: 760px) {
      .disposicion { grid-template-columns: 1fr; }
      .lista { position: static; }
      .lista ul { max-height: 240px; }
      .sin-eleccion { min-height: 140px; }
    }
  `,
})
export class Ataques implements OnInit {
  private api = inject(Api);
  private ruta = inject(ActivatedRoute);
  private router = inject(Router);
  private destroy = inject(DestroyRef);

  buscar$ = new Subject<string>();
  ataques = signal<Ataque[]>([]);
  detalle = signal<AtaqueConPokemon | null>(null);
  error = signal('');

  ngOnInit(): void {
    // switchMap cancela la búsqueda anterior si el usuario sigue escribiendo
    this.buscar$.pipe(debounceTime(250), distinctUntilChanged(),
      switchMap((t) => this.api.ataques(t.trim())), takeUntilDestroyed(this.destroy))
      .subscribe({ next: (a) => this.ataques.set(a), error: (e) => this.error.set(mensajeError(e)) });
    this.api.ataques('').subscribe({ next: (a) => this.ataques.set(a), error: (e) => this.error.set(mensajeError(e)) });

    const id = Number(this.ruta.snapshot.queryParamMap.get('id'));
    if (id) this.elegir(id);
  }

  elegir(id: number): void {
    this.router.navigate([], { queryParams: { id }, replaceUrl: true });
    this.api.pokemonDeAtaque(id).subscribe({ next: (d) => this.detalle.set(d), error: (e) => this.error.set(mensajeError(e)) });
  }
}
