// Tarjeta reutilizable en todas las listas (Pokédex, tipos, ataques, regiones).
import { Component, computed, input } from '@angular/core';
import { RouterLink } from '@angular/router';
import { InsigniaTipo } from './insignia-tipo';
import { colorTipo, formatoNumero } from '../core/colores-tipo';

@Component({
  selector: 'app-tarjeta-pokemon',
  imports: [RouterLink, InsigniaTipo],
  template: `
    <a class="tarjeta" [routerLink]="['/pokemon', numero()]" [style.--acento]="acento()">
      <div class="foto">
        <span class="num numero">{{ numeroTexto() }}</span>
        @if (etiqueta()) { <span class="etiqueta">{{ etiqueta() }}</span> }
        @if (imagen()) { <img [src]="imagen()" [alt]="nombre()" loading="lazy" width="120" height="120"> }
      </div>
      <div class="datos">
        <strong>{{ nombre() }}</strong>
        @if (japones()) { <span class="ja">{{ japones() }}</span> }
        <div class="tipos">
          @if (tipo1()) { <app-insignia-tipo [nombre]="tipo1()!" /> }
          @if (tipo2()) { <app-insignia-tipo [nombre]="tipo2()!" [posicion]="2" /> }
        </div>
      </div>
    </a>`,
  styles: `
    .tarjeta {
      display: flex; flex-direction: column; height: 100%;
      border-radius: 16px; overflow: hidden; text-decoration: none;
      background: var(--superficie); border: 1px solid var(--borde);
      transition: border-color .15s;
    }
    .tarjeta:hover { border-color: var(--acento); }
    .foto {
      position: relative; display: grid; place-items: center; height: 136px;
      background: color-mix(in srgb, var(--acento) 16%, var(--superficie));
    }
    .foto img { width: 112px; height: 112px; object-fit: contain; position: relative; }
    .num { position: absolute; left: .6rem; top: .45rem; font-size: .875rem;
      color: color-mix(in srgb, var(--acento) 70%, var(--tinta)); }
    .etiqueta { position: absolute; right: .5rem; top: .45rem; font-size: .75rem; font-weight: 600;
      background: var(--superficie); color: var(--tinta-2); padding: .05rem .45rem; border-radius: var(--r-chico); }
    .datos { display: grid; gap: .15rem; padding: .65rem .75rem .8rem; }
    strong { font-family: var(--fuente-titulo); font-weight: 700; font-size: 1.0625rem; line-height: 1.2; }
    .ja { font-size: .8125rem; color: var(--tinta-2); }
    .tipos { display: flex; gap: .3rem; flex-wrap: wrap; margin-top: .35rem; }
    .tipos app-insignia-tipo { font-size: .8125rem; }
  `,
})
export class TarjetaPokemon {
  numero = input.required<number>();
  nombre = input.required<string>();
  japones = input<string | null>(null);
  imagen = input<string | null>(null);
  tipo1 = input<string | null>(null);
  tipo2 = input<string | null>(null);
  /** Texto opcional en la esquina, p. ej. el número regional (RQ-21). */
  etiqueta = input<string | null>(null);

  numeroTexto = computed(() => formatoNumero(this.numero()));
  acento = computed(() => colorTipo(this.tipo1()));
}
