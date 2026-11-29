// Estadísticas: cifras de la Pokédex calculadas por la API con las
// consultas avanzadas (sección 7) y el historial de borrados (sección 8.3).
import { Component, OnInit, computed, inject, signal } from '@angular/core';
import { DatePipe, DecimalPipe } from '@angular/common';
import { RouterLink } from '@angular/router';
import { Api, mensajeError } from '../core/api';
import { Auditoria, Estadisticas as Datos, Fila, Region } from '../core/modelos';
import { colorTipo, formatoNumero } from '../core/colores-tipo';

@Component({
  selector: 'app-estadisticas',
  imports: [RouterLink, DatePipe, DecimalPipe],
  template: `
    <div class="contenedor">
      <header class="titulo-seccion"><h1>Estadísticas</h1><p>Cifras de la Pokédex por tipo, región y ataque</p></header>
      @if (error()) { <p class="error">{{ error() }}</p> }

      @if (datos(); as d) {
        <div class="tablero">

          <section class="panel resumen-tipos">
            <h2>Resumen por tipo</h2>
            <div class="tabla-scroll">
              <table class="tabla">
                <thead><tr><th>Tipo</th><th class="num">Pokémon</th><th class="num">Peso promedio</th><th>Ataque más fuerte</th><th class="num">Poder</th></tr></thead>
                <tbody>
                  @for (t of d.resumen_por_tipo; track t['nombre_tipo']) {
                    <tr>
                      <td><span class="punto" [style.background]="color($any(t['nombre_tipo']))"></span>{{ t['nombre_tipo'] }}</td>
                      <td class="num numero">
                        <span class="barra-num"><i [style.width.%]="porcentaje($any(t['cantidad_pokemon']))" [style.background]="color($any(t['nombre_tipo']))"></i></span>
                        {{ t['cantidad_pokemon'] }}</td>
                      <td class="num numero">{{ $any(t['peso_promedio_kg']) | number: '1.1-1' }} kg</td>
                      <td>{{ t['ataque_mas_poderoso'] ?? '—' }}</td>
                      <td class="num numero">{{ t['poder_maximo'] ?? '—' }}</td>
                    </tr>
                  }
                </tbody>
              </table>
            </div>
          </section>

          <section class="panel">
            <h2>Pokémon compartidos entre dos regiones</h2>
            <div class="dos">
              <select class="campo" aria-label="Primera región" (change)="r1.set(+$any($event.target).value); cargarCompartidos()">
                @for (r of regiones(); track r.id_region) { <option [value]="r.id_region" [selected]="r.id_region === r1()">{{ r.nombre_region }}</option> }
              </select>
              <select class="campo" aria-label="Segunda región" (change)="r2.set(+$any($event.target).value); cargarCompartidos()">
                @for (r of regiones(); track r.id_region) { <option [value]="r.id_region" [selected]="r.id_region === r2()">{{ r.nombre_region }}</option> }
              </select>
            </div>
            <p class="cifra"><span class="numero">{{ compartidos().length }}</span> Pokémon aparecen en las dos</p>
            <div class="enlaces">
              @for (p of compartidos().slice(0, 24); track p['numero_nacional']) {
                <a [routerLink]="['/pokemon', p['numero_nacional']]">{{ p['nombre_latino'] }}</a>
              }
              @if (compartidos().length > 24) { <span class="nota">y {{ compartidos().length - 24 }} más</span> }
            </div>
          </section>

          <section class="panel">
            <h2>Los que aprenden más ataques</h2>
            <ol class="lista">
              @for (p of d.mas_versatiles; track p['numero_nacional']) {
                <li><a [routerLink]="['/pokemon', p['numero_nacional']]">{{ p['nombre_latino'] }}</a>
                  <span class="numero">{{ p['ataques'] }}</span></li>
              }
            </ol>
          </section>

          <section class="panel">
            <h2>Regiones sin Pokémon</h2>
            <div class="enlaces">
              @for (r of d.regiones_sin_pokemon; track r['id_region']) {
                <span class="vacia">{{ r['nombre_region'] }}</span>
              } @empty { <p class="nota">Todas las regiones tienen Pokémon.</p> }
            </div>
          </section>

          <section class="panel ancha">
            <h2 class="con-campo">Tipos con más de
              <input class="campo mini" type="number" min="0" max="200" [value]="minimo()" aria-label="Cantidad mínima"
                     (change)="minimo.set(+$any($event.target).value); cargar()"> Pokémon en cada región</h2>
            @for (g of tiposPorRegion(); track g.region) {
              <div class="fila-region">
                <strong>{{ g.region }}</strong>
                <div class="insignias">
                  @for (t of g.tipos; track t['nombre_tipo']) {
                    <span class="tipo" [style.background-color]="color($any(t['nombre_tipo']))">{{ t['nombre_tipo'] }} <small class="numero">{{ t['cantidad'] }}</small></span>
                  }
                </div>
              </div>
            } @empty { <p class="nota">Ningún tipo pasa de ese número en ninguna región.</p> }
          </section>

          <section class="panel ancha">
            <h2>Los 3 ataques más fuertes de cada tipo</h2>
            <div class="ranking">
              @for (g of ranking(); track g.tipo) {
                <div class="caja-ranking" [style.--c]="color(g.tipo)">
                  <strong>{{ g.tipo }}</strong>
                  <ol>
                    @for (a of g.ataques; track a['nombre_ataque']) {
                      <li><span class="puesto numero">{{ a['puesto'] }}</span> {{ a['nombre_ataque'] }} <span class="numero poder">{{ a['poder'] }}</span></li>
                    }
                  </ol>
                </div>
              }
            </div>
          </section>

          <section class="panel ancha">
            <h2>Pokémon que no evolucionan</h2>
            <div class="enlaces">
              @for (p of d.sin_evolucion; track p['numero_nacional']) {
                <a [routerLink]="['/pokemon', p['numero_nacional']]"><span class="numero">{{ num($any(p['numero_nacional'])) }}</span> {{ p['nombre_latino'] }}</a>
              }
            </div>
          </section>

          <section class="panel ancha">
            <h2>Historial de borrados</h2>
            <div class="tabla-scroll">
              <table class="tabla">
                <thead><tr><th>Fecha</th><th>Qué se borró</th><th>Usuario</th></tr></thead>
                <tbody>
                  @for (a of auditoria(); track a.id_auditoria) {
                    <tr>
                      <td class="numero">{{ a.fecha_borrado | date: 'yyyy-MM-dd HH:mm' }}</td>
                      <td>{{ a.detalle }}</td><td>{{ a.usuario }}</td>
                    </tr>
                  } @empty { <tr><td colspan="3" class="nota">Todavía no se ha borrado nada.</td></tr> }
                </tbody>
              </table>
            </div>
          </section>
        </div>
      } @else if (!error()) {
        <p class="estado">Cargando estadísticas…</p>
      }
    </div>`,
  styles: `
    .tablero { display: grid; grid-template-columns: repeat(3, minmax(0, 1fr)); gap: 1rem; align-items: start; }
    .resumen-tipos { grid-column: 1 / -1; }
    .ancha { grid-column: 1 / -1; }
    h2 { margin-bottom: .9rem; }
    .con-campo { display: flex; align-items: center; gap: .5rem; flex-wrap: wrap; }
    .mini { width: 5rem; min-height: 38px; padding: .3rem .6rem; font-size: 1rem; }
    .punto { display: inline-block; width: 10px; height: 10px; border-radius: 3px; margin-right: .5rem; }
    .barra-num { display: inline-block; width: 90px; height: 6px; border-radius: 3px; background: var(--superficie-2); margin-right: .6rem; vertical-align: middle; overflow: hidden; }
    .barra-num i { display: block; height: 100%; border-radius: 3px; }
    .dos { display: grid; grid-template-columns: 1fr 1fr; gap: .5rem; }
    .cifra { margin: .9rem 0 .6rem; color: var(--tinta-2); }
    .cifra .numero { font-size: 2rem; color: var(--tinta); margin-right: .3rem; }
    .enlaces { display: flex; flex-wrap: wrap; gap: .35rem; }
    .enlaces a, .vacia { padding: .25rem .6rem; border-radius: 8px; background: var(--superficie-2); border: 1px solid var(--borde);
      text-decoration: none; font-size: .875rem; }
    .enlaces a:hover { border-color: var(--tinta-2); }
    .enlaces .numero { color: var(--tinta-2); margin-right: .2rem; }
    .vacia { background: #fdecea; border-color: #f4c7c1; color: #8a1c14; font-weight: 600; }
    .lista { margin: 0; padding-left: 1.5rem; }
    .lista li { padding: .2rem 0; }
    .lista li::marker { font-family: var(--fuente-titulo); color: var(--tinta-2); }
    .lista a { text-decoration: none; font-weight: 500; }
    .lista a:hover { text-decoration: underline; }
    .lista .numero { float: right; color: var(--tinta-2); }
    .fila-region { display: grid; grid-template-columns: 7rem 1fr; gap: .75rem; padding: .6rem 0; border-top: 1px solid var(--borde); align-items: start; }
    .fila-region strong { font-family: var(--fuente-titulo); padding-top: .15rem; }
    .insignias { display: flex; flex-wrap: wrap; gap: .35rem; }
    .insignias small { opacity: .85; }
    .ranking { display: grid; grid-template-columns: repeat(auto-fill, minmax(220px, 1fr)); gap: .6rem; }
    .caja-ranking { border-top: 4px solid var(--c); background: var(--superficie-2); border-radius: var(--r); padding: .6rem .8rem; }
    .caja-ranking strong { font-family: var(--fuente-titulo); }
    .caja-ranking ol { list-style: none; padding: 0; margin: .35rem 0 0; font-size: .9375rem; }
    .caja-ranking li { display: flex; gap: .4rem; padding: .1rem 0; }
    .puesto { color: var(--tinta-2); width: 1rem; }
    .poder { margin-left: auto; color: var(--tinta-2); }
    .nota { color: var(--tinta-2); margin: 0; }
    @media (max-width: 960px) { .tablero { grid-template-columns: minmax(0, 1fr) minmax(0, 1fr); } }
    @media (max-width: 640px) {
      .tablero { grid-template-columns: minmax(0, 1fr); }
      .fila-region { grid-template-columns: 1fr; gap: .35rem; }
      .barra-num { display: none; }
    }
  `,
})
export class Estadisticas implements OnInit {
  private api = inject(Api);

  datos = signal<Datos | null>(null);
  regiones = signal<Region[]>([]);
  auditoria = signal<Auditoria[]>([]);
  compartidos = signal<Fila[]>([]);
  minimo = signal(30);
  r1 = signal(1);
  r2 = signal(2);
  error = signal('');
  color = colorTipo;
  num = formatoNumero;

  /** Agrupa las filas de la consulta 5 por región. */
  tiposPorRegion = computed(() => agrupar(this.datos()?.tipos_por_region ?? [], 'nombre_region')
    .map(([region, tipos]) => ({ region, tipos })));

  /** Para la barra de la tabla por tipo: proporción frente al tipo con más Pokémon. */
  porcentaje(cantidad: number): number {
    const max = Math.max(...(this.datos()?.resumen_por_tipo ?? []).map((t) => Number(t['cantidad_pokemon'])), 1);
    return (cantidad / max) * 100;
  }

  /** Agrupa las filas de la consulta 12 por tipo. */
  ranking = computed(() => agrupar(this.datos()?.ranking_ataques ?? [], 'nombre_tipo')
    .map(([tipo, ataques]) => ({ tipo, ataques })));

  ngOnInit(): void {
    this.api.regiones().subscribe({ next: (r) => this.regiones.set(r) });
    this.api.auditoria().subscribe({ next: (a) => this.auditoria.set(a) });
    this.cargar();
    this.cargarCompartidos();
  }

  cargar(): void {
    this.api.estadisticas(this.minimo()).subscribe({
      next: (d) => this.datos.set(d),
      error: (e) => this.error.set(mensajeError(e)),
    });
  }

  cargarCompartidos(): void {
    this.api.compartidos(this.r1(), this.r2()).subscribe({
      next: (c) => this.compartidos.set(c),
      error: (e) => this.error.set(mensajeError(e)),
    });
  }
}

/** Agrupa filas por una columna conservando el orden en que llegan. */
function agrupar(filas: Fila[], columna: string): [string, Fila[]][] {
  const grupos = new Map<string, Fila[]>();
  for (const f of filas) {
    const clave = String(f[columna]);
    grupos.set(clave, [...(grupos.get(clave) ?? []), f]);
  }
  return [...grupos.entries()];
}
