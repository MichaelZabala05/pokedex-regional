// RQ-17 a RQ-22: regiones, sus Pokédex regionales y subregiones.
// Al elegir una Pokédex se ven los números REGIONAL y NACIONAL a la vez.
import { Component, OnInit, computed, inject, signal } from '@angular/core';
import { ActivatedRoute, Router } from '@angular/router';
import { Api, mensajeError } from '../core/api';
import { PokemonDeLista, Region } from '../core/modelos';
import { formatoNumero } from '../core/colores-tipo';
import { TarjetaPokemon } from '../shared/tarjeta-pokemon';

@Component({
  selector: 'app-regiones',
  imports: [TarjetaPokemon],
  template: `
    <div class="contenedor">
      <header class="titulo-seccion"><h1>Regiones</h1><p>Pokédex regionales y zonas de cada región</p></header>
      @if (error()) { <p class="error">{{ error() }}</p> }

      <nav class="regiones" aria-label="Regiones">
        @for (r of regiones(); track r.id_region) {
          <button [class.activo]="r.id_region === regionId()" (click)="regionId.set(r.id_region)">{{ r.nombre_region }}</button>
        }
      </nav>

      @if (region(); as r) {
        <section class="panel selector">
          <div>
            <h3>Pokédex de {{ r.nombre_region }}</h3>
            <div class="opciones">
              @for (p of r.pokedex; track p.id_pokedex_regional) {
                <button [class.activo]="modo() === 'pokedex' && seleccion() === p.id_pokedex_regional"
                        (click)="verPokedex(p.id_pokedex_regional)">
                  {{ p.nombre_pokedex }} <span class="numero">{{ p.cantidad }}</span></button>
              } @empty { <p class="nota">Esta región no tiene Pokédex propia.</p> }
            </div>
          </div>
          @if (r.subregiones.length) {
            <div>
              <h3>Zonas</h3>
              <div class="opciones">
                @for (s of r.subregiones; track s.id_subregion) {
                  <button [class.activo]="modo() === 'sub' && seleccion() === s.id_subregion"
                          (click)="verSubregion(s.id_subregion)">
                    {{ s.nombre_subregion }} <span class="numero">{{ s.cantidad }}</span></button>
                }
              </div>
            </div>
          }
        </section>
      }

      @if (titulo()) { <h2 class="titulo-lista">{{ titulo() }}</h2> }
      <section class="rejilla">
        @for (p of lista(); track p.numero_nacional) {
          <app-tarjeta-pokemon [numero]="p.numero_nacional" [nombre]="p.nombre_latino" [imagen]="p.imagen_normal"
            [tipo1]="p.tipo_principal" [tipo2]="p.tipo_secundario"
            [etiqueta]="p.numero_regional !== undefined ? 'Regional ' + num(p.numero_regional, 3) : null" />
        }
      </section>
    </div>`,
  styles: `
    .regiones { display: flex; gap: .25rem; overflow-x: auto; margin-bottom: 1rem; padding-bottom: 2px; border-bottom: 1px solid var(--borde); }
    .regiones button { flex: none; min-height: 46px; padding: .5rem 1rem; border: 0; background: transparent;
      font-family: var(--fuente-titulo); font-weight: 600; font-size: 1.0625rem; color: var(--tinta-2);
      border-bottom: 3px solid transparent; margin-bottom: -3px; }
    .regiones button:hover { color: var(--tinta); }
    .regiones button.activo { color: var(--tinta); border-color: var(--carcasa); }
    .selector { display: grid; grid-template-columns: minmax(0, 2fr) minmax(0, 1fr); gap: 1.5rem; margin-bottom: 1.5rem; }
    .selector h3 { margin-bottom: .6rem; }
    .titulo-lista { font-size: 1.5rem; margin-bottom: 1rem; }
    .nota { color: var(--tinta-2); margin: 0; }
    @media (max-width: 760px) { .selector { grid-template-columns: 1fr; } }
  `,
})
export class Regiones implements OnInit {
  private api = inject(Api);
  private ruta = inject(ActivatedRoute);
  private router = inject(Router);

  regiones = signal<Region[]>([]);
  regionId = signal<number | null>(null);
  modo = signal<'pokedex' | 'sub' | null>(null);
  seleccion = signal<number | null>(null);
  lista = signal<PokemonDeLista[]>([]);
  error = signal('');
  num = formatoNumero;

  region = computed(() => this.regiones().find((r) => r.id_region === this.regionId()) ?? null);
  titulo = computed(() => {
    const p = this.lista()[0];
    if (!p) return '';
    return this.modo() === 'pokedex'
      ? `Pokédex ${p.nombre_pokedex}`
      : `${p.nombre_subregion} (${p.region_principal})`;
  });

  ngOnInit(): void {
    this.api.regiones().subscribe({
      next: (r) => {
        this.regiones.set(r);
        const qp = this.ruta.snapshot.queryParamMap;
        const pokedex = Number(qp.get('pokedex'));
        const sub = Number(qp.get('sub'));
        if (pokedex) {
          this.regionId.set(r.find((x) => x.pokedex.some((p) => p.id_pokedex_regional === pokedex))?.id_region ?? r[0].id_region);
          this.verPokedex(pokedex);
        } else if (sub) {
          this.regionId.set(r.find((x) => x.subregiones.some((s) => s.id_subregion === sub))?.id_region ?? r[0].id_region);
          this.verSubregion(sub);
        } else {
          this.regionId.set(r[0]?.id_region ?? null);
          if (r[0]?.pokedex[0]) this.verPokedex(r[0].pokedex[0].id_pokedex_regional);
        }
      },
      error: (e) => this.error.set(mensajeError(e)),
    });
  }

  verPokedex(id: number): void {
    this.modo.set('pokedex'); this.seleccion.set(id);
    this.router.navigate([], { queryParams: { pokedex: id }, replaceUrl: true });
    this.api.pokemonDePokedex(id).subscribe({ next: (l) => this.lista.set(l), error: (e) => this.error.set(mensajeError(e)) });
  }

  verSubregion(id: number): void {
    this.modo.set('sub'); this.seleccion.set(id);
    this.router.navigate([], { queryParams: { sub: id }, replaceUrl: true });
    this.api.pokemonDeSubregion(id).subscribe({ next: (l) => this.lista.set(l), error: (e) => this.error.set(mensajeError(e)) });
  }
}
