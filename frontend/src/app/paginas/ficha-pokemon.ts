// Ficha de un Pokémon:
//  lado izquierdo -> el "escáner": imagen grande y cambio Normal / Shiny
//  lado derecho   -> datos, ataques, cadena evolutiva, nombres y regiones
//  acciones       -> Editar y Eliminar (con alerta de confirmación)
// En celular los dos lados se apilan y se pasa de Pokémon deslizando el dedo.
import { Component, DestroyRef, HostListener, OnInit, computed, inject, signal } from '@angular/core';
import { takeUntilDestroyed } from '@angular/core/rxjs-interop';
import { ActivatedRoute, Router, RouterLink } from '@angular/router';
import { Api, mensajeError } from '../core/api';
import { FichaPokemon, NumeroRegional } from '../core/modelos';
import { ConfirmarBorrado } from '../shared/confirmar-borrado';
import { colorTipo, formatoNumero } from '../core/colores-tipo';
import { InsigniaTipo } from '../shared/insignia-tipo';

type Pestana = 'datos' | 'ataques' | 'evolucion' | 'nombres' | 'regiones';

@Component({
  selector: 'app-ficha-pokemon',
  imports: [RouterLink, InsigniaTipo, ConfirmarBorrado],
  template: `
    <div class="contenedor">
      @if (error()) { <p class="error">{{ error() }}</p> }

      @if (ficha(); as f) {
        <nav class="paso" aria-label="Navegar entre Pokémon">
          <button class="boton secundario" [disabled]="!f.anterior" (click)="ir(f.anterior)" aria-label="Pokémon anterior">‹ {{ numero(f.anterior) }}</button>
          <a class="volver" routerLink="/pokedex">Volver a la Pokédex</a>
          <button class="boton secundario" [disabled]="!f.siguiente" (click)="ir(f.siguiente)" aria-label="Pokémon siguiente">{{ numero(f.siguiente) }} ›</button>
        </nav>

        <article class="ficha" [style.--acento]="acento()"
                 (touchstart)="tocarInicio($event)" (touchend)="tocarFin($event)">

          <section class="escaner" [class.shiny]="esShiny()">
            <span class="marca-agua numero" aria-hidden="true">{{ numero(f.numero_nacional) }}</span>
            <div class="foto">
              @if (imagenActual(); as img) {
                <img [src]="img" [alt]="f.nombre_latino + ' ' + variante()" (error)="imagenFallida()">
              } @else {
                <p class="sin-imagen">Sin imagen para esta variante</p>
              }
            </div>

            <div class="controles">
              <!-- RQ-16: alternar Normal / Shiny -->
              <div class="alternar" role="radiogroup" aria-label="Variante de color">
                @for (v of f.variantes; track v.id_variante) {
                  <button role="radio" [attr.aria-checked]="variante() === v.tipo_color"
                          [class.activo]="variante() === v.tipo_color" [disabled]="!v.disponible"
                          [attr.title]="v.disponible ? null : 'Esta variante no se puede obtener'"
                          (click)="cambiarVariante(v.tipo_color)">{{ v.tipo_color }}</button>
                }
              </div>
              <!-- RQ-25: varias imágenes por variante -->
              @if (imagenesVariante().length > 1) {
                <div class="miniaturas">
                  @for (img of imagenesVariante(); track img.id_imagen; let i = $index) {
                    <button [class.activo]="i === indiceImagen()" (click)="indiceImagen.set(i)"
                            [attr.aria-label]="'Imagen ' + (i + 1)">
                      <img [src]="img.url_imagen" alt="" loading="lazy">
                    </button>
                  }
                </div>
              }
            </div>
          </section>

          <section class="detalle">
            <header class="encabezado">
              <div>
                <p class="num numero">N.º {{ numero(f.numero_nacional) }}</p>
                <h1>{{ f.nombre_latino }}</h1>
                @if (f.nombre_japones) {
                  <p class="japones">{{ f.nombre_japones }}@if (f.nombre_romaji) { <span>({{ f.nombre_romaji }})</span> }</p>
                }
              </div>
              <div class="acciones">
                <a class="boton secundario" [routerLink]="['/editar', f.numero_nacional]">Editar</a>
                <button class="boton borrar" (click)="confirmando.set(true)">Eliminar</button>
              </div>
            </header>

            <div class="tipos">
              @for (t of f.tipos; track t.id_tipo) {
                <a [routerLink]="['/tipos']" [queryParams]="{ id: t.id_tipo }">
                  <app-insignia-tipo [nombre]="t.nombre_tipo" [posicion]="t.posicion_tipo" [mostrarPosicion]="true" />
                </a>
              }
            </div>

            <nav class="pestanas" role="tablist">
              <button role="tab" [class.activo]="pestana() === 'datos'" (click)="pestana.set('datos')">Datos</button>
              <button role="tab" [class.activo]="pestana() === 'ataques'" (click)="pestana.set('ataques')">Ataques <span class="cuenta">{{ f.ataques.length }}</span></button>
              <button role="tab" [class.activo]="pestana() === 'evolucion'" (click)="pestana.set('evolucion')">Evolución</button>
              <button role="tab" [class.activo]="pestana() === 'nombres'" (click)="pestana.set('nombres')">Nombres</button>
              <button role="tab" [class.activo]="pestana() === 'regiones'" (click)="pestana.set('regiones')">Regiones</button>
            </nav>

            @switch (pestana()) {
              @case ('datos') {
                @if (f.descripcion) { <p class="descripcion">{{ f.descripcion }}</p> }
                <dl class="medidas">
                  <div><dt>Género</dt><dd>{{ simboloGenero(f.nombre_genero) }} {{ f.nombre_genero }}</dd></div>
                  <div><dt>Altura</dt><dd><span class="numero">{{ f.altura_m }}</span> m</dd></div>
                  <div><dt>Peso</dt><dd><span class="numero">{{ f.peso_kg }}</span> kg <small>{{ clasePeso(f.peso_kg) }}</small></dd></div>
                </dl>
                <h3 class="sub">Habilidades</h3>
                <ul class="habilidades">
                  @for (h of f.habilidades; track h.nombre) {
                    <li>
                      <strong>{{ h.nombre }}</strong> @if (h.es_oculta) { <span class="oculta">Oculta</span> }
                      @if (h.descripcion) { <p>{{ h.descripcion }}</p> }
                    </li>
                  } @empty { <li class="nota">Sin habilidades registradas.</li> }
                </ul>
              }
              @case ('nombres') {
                <dl class="nombres">
                  @for (n of f.nombres; track n.codigo_idioma) {
                    <div>
                      <dt>{{ n.nombre_idioma }}</dt>
                      <dd>
                        <strong>{{ n.nombre }}</strong>
                        @if (n.significado) {
                          <p>{{ n.significado }}</p>
                          @if (n.origen_etimologico) { <p class="origen">Origen: {{ n.origen_etimologico }}</p> }
                        }
                      </dd>
                    </div>
                  }
                </dl>
                @if (!tieneSignificado()) {
                  <p class="nota">Este Pokémon todavía no tiene el significado de su nombre.
                    <a [routerLink]="['/registrar']" [queryParams]="{ numero: f.numero_nacional }">Agregar significado</a></p>
                }
              }
              @case ('ataques') {
                <div class="tabla-scroll">
                  <table class="tabla ataques">
                    <thead><tr><th>Ataque</th><th>Tipo</th><th>Categoría</th><th class="num">Poder</th><th class="num">Precisión</th></tr></thead>
                    <tbody>
                      @for (a of f.ataques; track a.id_ataque) {
                        <tr>
                          <td><a [routerLink]="['/ataques']" [queryParams]="{ id: a.id_ataque }">{{ a.nombre_ataque }}</a></td>
                          <td><app-insignia-tipo [nombre]="a.tipo" /></td>
                          <td><span class="categoria" [attr.data-cat]="a.categoria">{{ a.categoria }}</span></td>
                          <td class="num numero">{{ a.poder ?? '—' }}</td>
                          <td class="num numero">{{ a.precision !== null ? a.precision + '%' : '—' }}</td>
                        </tr>
                      } @empty { <tr><td colspan="5" class="nota">Sin ataques registrados.</td></tr> }
                    </tbody>
                  </table>
                </div>
                <p class="nota">Un guion significa que el ataque no hace daño o que nunca falla.</p>
              }
              @case ('evolucion') {
                @if (f.evoluciones.length > 1) {
                  <ol class="cadena">
                    @for (e of f.evoluciones; track e.numero_nacional) {
                      <li [class.actual]="e.numero_nacional === f.numero_nacional">
                        <a [routerLink]="['/pokemon', e.numero_nacional]">
                          @if (e.imagen_normal) { <img [src]="e.imagen_normal" [alt]="e.nombre_latino" loading="lazy"> }
                          <span class="numero">{{ numero(e.numero_nacional) }}</span>
                          <strong>{{ e.nombre_latino }}</strong>
                        </a>
                        @if (e.metodo) {
                          <small class="metodo">{{ e.metodo }}@if (e.nivel_minimo) {, nivel {{ e.nivel_minimo }}}</small>
                        } @else { <small class="metodo">Forma base</small> }
                      </li>
                    }
                  </ol>
                } @else {
                  <p class="nota">Este Pokémon no evoluciona ni proviene de otro.</p>
                }
              }
              @case ('regiones') {
                <div class="tabla-scroll">
                  <table class="tabla">
                    <thead><tr><th>Región</th><th>Pokédex</th><th class="num">N.º regional</th></tr></thead>
                    <tbody>
                      @for (r of f.pokedex_regionales; track r.id_pokedex_regional) {
                        <tr class="clic" (click)="irPokedex(r)">
                          <td>{{ r.nombre_region }}</td><td>{{ r.nombre_pokedex }}</td>
                          <td class="num numero">{{ numero(r.numero_regional, 3) }}</td>
                        </tr>
                      } @empty { <tr><td colspan="3" class="nota">No aparece en ninguna Pokédex regional.</td></tr> }
                    </tbody>
                  </table>
                </div>
                @if (f.subregiones.length) {
                  <h3 class="sub">Subregiones</h3>
                  <div class="opciones">
                    @for (s of f.subregiones; track s.id_subregion) {
                      <a class="enlace-sub" [routerLink]="['/regiones']" [queryParams]="{ sub: s.id_subregion }">
                        {{ s.nombre_subregion }} <small>{{ s.region_principal }}</small></a>
                    }
                  </div>
                }
              }
            }
          </section>
        </article>

        <!-- Alerta de confirmación antes de borrar: dice qué se elimina -->
        @if (confirmando()) {
          <app-confirmar-borrado
            [mensaje]="'¿Eliminar a ' + f.nombre_latino + ' (N.º ' + numero(f.numero_nacional) + ')?'"
            [detalles]="detallesBorrado()" [ocupado]="eliminando()"
            (confirmar)="eliminar()" (cancelar)="confirmando.set(false)" />
        }
      } @else if (!error()) {
        <p class="estado">Cargando ficha…</p>
      }
    </div>`,
  styles: `
    .paso { display: flex; justify-content: space-between; align-items: center; gap: .5rem; margin-bottom: 1rem; }
    .paso .boton { min-width: 88px; font-variant-numeric: tabular-nums; }
    .volver { color: var(--tinta-2); font-weight: 500; text-underline-offset: 3px; }

    /* minmax(0, 1fr): sin esto, una tabla ancha estira la columna más allá de la pantalla */
    .ficha { display: grid; grid-template-columns: minmax(0, 5fr) minmax(0, 7fr); gap: 1rem; align-items: start; }

    /* ---- Escáner ---- */
    .escaner {
      position: sticky; top: 76px; overflow: hidden;
      display: grid; gap: 1rem; padding: 1.25rem; border-radius: var(--r-grande);
      background: var(--acento); color: #fff;
      transition: background .4s;
    }
    .escaner.shiny { background: color-mix(in srgb, var(--acento) 55%, #2a1f00); }
    .marca-agua {
      position: absolute; left: .12em; top: -.16em; font-size: clamp(6rem, 11vw, 9rem); font-weight: 700; line-height: 1;
      color: transparent; -webkit-text-stroke: 2px rgba(255, 255, 255, .35); pointer-events: none; letter-spacing: -.04em;
    }
    .foto {
      position: relative; aspect-ratio: 1; width: min(100%, 380px); margin: 1.5rem auto 0; display: grid; place-items: center;
      border-radius: 50%; background: radial-gradient(circle, rgba(255,255,255,.95) 0 48%, rgba(255,255,255,.28) 48.5% 63%, transparent 63.5%);
    }
    .foto img { width: 86%; height: 86%; object-fit: contain; filter: drop-shadow(0 12px 10px rgba(0,0,0,.22)); animation: aparecer .3s ease-out; }
    .sin-imagen { color: var(--tinta-2); text-align: center; padding: 0 2rem; }
    .controles { display: grid; gap: .75rem; justify-items: center; position: relative; }
    .alternar { display: flex; background: rgba(0, 0, 0, .22); border-radius: 12px; padding: 4px; }
    .alternar button { border: 0; background: transparent; color: #fff; min-height: 40px; padding: .4rem 1.2rem; border-radius: 9px;
      font-family: var(--fuente-titulo); font-weight: 600; font-size: 1rem; }
    .alternar button.activo { background: #fff; color: var(--tinta); }
    .alternar button:disabled { opacity: .4; cursor: not-allowed; }
    .miniaturas { display: flex; gap: .5rem; }
    .miniaturas button { width: 56px; height: 56px; padding: 4px; border-radius: 12px; border: 2px solid transparent; background: rgba(255,255,255,.85); }
    .miniaturas button.activo { border-color: #fff; background: #fff; }
    .miniaturas img { width: 100%; height: 100%; object-fit: contain; }

    /* ---- Detalle ---- */
    .detalle { background: var(--superficie); border: 1px solid var(--borde); border-radius: var(--r-grande); padding: clamp(1.1rem, 2.5vw, 1.75rem); min-height: 560px; }
    .encabezado { display: flex; justify-content: space-between; align-items: flex-start; gap: 1rem; flex-wrap: wrap; }
    .num { margin: 0; color: color-mix(in srgb, var(--acento) 75%, var(--tinta)); font-size: 1.0625rem; }
    h1 { font-size: clamp(2.25rem, 5vw, 3.25rem); margin: .1rem 0 .15rem; letter-spacing: -.025em; }
    .japones { margin: 0; color: var(--tinta-2); font-size: 1.0625rem; }
    .japones span { margin-left: .4rem; }
    .acciones { display: flex; gap: .5rem; }
    .borrar { background: transparent; color: var(--peligro); border: 1px solid #efc4bf; }
    .borrar:hover { background: #fdecea; }
    .tipos { display: flex; gap: .5rem; flex-wrap: wrap; margin: 1rem 0 1.25rem; font-size: 1rem; }
    .tipos a { text-decoration: none; }

    .pestanas { display: flex; gap: .25rem; border-bottom: 1px solid var(--borde); margin-bottom: 1.25rem; overflow-x: auto; }
    .pestanas button { border: 0; background: transparent; min-height: 44px; padding: .5rem .85rem; white-space: nowrap;
      font-family: var(--fuente-titulo); font-weight: 600; font-size: 1rem; color: var(--tinta-2);
      border-bottom: 3px solid transparent; margin-bottom: -1px; }
    .pestanas button.activo { color: var(--tinta); border-color: var(--acento); }
    .cuenta { font-size: .8125rem; background: var(--superficie-2); border-radius: 6px; padding: .05rem .4rem; margin-left: .2rem; }

    .descripcion { font-size: 1.125rem; line-height: 1.6; margin: 0 0 1.25rem; max-width: 60ch; }
    .medidas { display: grid; grid-template-columns: repeat(3, 1fr); gap: .5rem; margin: 0 0 1.5rem; }
    .medidas div { background: var(--superficie-2); border-radius: var(--r); padding: .7rem .9rem; }
    .medidas dt { font-size: .875rem; color: var(--tinta-2); }
    .medidas dd { margin: .15rem 0 0; font-weight: 600; font-size: 1.0625rem; }
    .medidas dd .numero { font-size: 1.25rem; }
    .medidas small { display: block; font-weight: 400; color: var(--tinta-2); font-size: .8125rem; }
    .sub { margin: 1.5rem 0 .6rem; }
    .habilidades { list-style: none; padding: 0; margin: 0; display: grid; gap: .75rem; }
    .habilidades p { margin: .15rem 0 0; font-size: .9375rem; color: var(--tinta-2); max-width: 65ch; }
    .oculta { font-size: .75rem; background: var(--grafito); color: #fff; border-radius: 6px; padding: .1rem .45rem; margin-left: .3rem; }

    .ataques td, .ataques th { white-space: nowrap; }
    .ataques a { text-decoration: none; font-weight: 500; }
    .ataques a:hover { text-decoration: underline; }
    .ataques app-insignia-tipo { font-size: .8125rem; }
    .categoria { font-size: .8125rem; font-weight: 600; padding: .15rem .5rem; border-radius: 6px; background: #e7ebef; color: var(--tinta-2); }
    .categoria[data-cat='Físico'] { background: #fbe3d6; color: #8a3414; }
    .categoria[data-cat='Especial'] { background: #dbe6fb; color: #22448a; }

    .cadena { list-style: none; padding: 0; margin: 0; display: grid; grid-template-columns: repeat(auto-fit, minmax(130px, 1fr)); gap: .6rem; }
    .cadena li { text-align: center; background: var(--superficie-2); border: 1px solid var(--borde); border-radius: var(--r); padding: .75rem .5rem; }
    .cadena li.actual { border: 2px solid var(--acento); background: color-mix(in srgb, var(--acento) 8%, var(--superficie)); }
    .cadena a { display: grid; justify-items: center; text-decoration: none; gap: .1rem; }
    .cadena img { width: 84px; height: 84px; object-fit: contain; }
    .cadena .numero { font-size: .8125rem; color: var(--tinta-2); }
    .metodo { display: block; margin-top: .35rem; color: var(--tinta-2); font-size: .8125rem; }

    .nombres { margin: 0; display: grid; }
    .nombres div { display: grid; grid-template-columns: 10rem 1fr; gap: .75rem; padding: .8rem 0; border-bottom: 1px solid var(--borde); }
    .nombres dt { color: var(--tinta-2); font-size: .9375rem; padding-top: .2rem; }
    .nombres dd { margin: 0; }
    .nombres dd strong { font-family: var(--fuente-titulo); font-size: 1.25rem; }
    .nombres dd p { margin: .25rem 0 0; max-width: 60ch; }
    .origen { font-size: .875rem; color: var(--tinta-2); }
    .nota { color: var(--tinta-2); font-size: .9375rem; }

    .enlace-sub { display: inline-flex; gap: .4rem; align-items: baseline; padding: .4rem .85rem; border-radius: 999px;
      border: 1px solid var(--borde); text-decoration: none; }
    .enlace-sub small { color: var(--tinta-2); }

    @keyframes aparecer { from { opacity: 0; transform: scale(.94); } }

    @media (max-width: 900px) {
      .ficha { grid-template-columns: minmax(0, 1fr); }
      .escaner { position: relative; top: 0; }
      .foto { width: min(100%, 260px); margin-top: .75rem; }
      .detalle { min-height: 0; }
      .nombres div { grid-template-columns: 1fr; gap: .2rem; }
      .medidas { grid-template-columns: 1fr 1fr; }
    }
  `,
})
export class FichaPokemonPagina implements OnInit {
  private api = inject(Api);
  private ruta = inject(ActivatedRoute);
  private router = inject(Router);
  private destroy = inject(DestroyRef);

  ficha = signal<FichaPokemon | null>(null);
  error = signal('');
  variante = signal<'Normal' | 'Shiny'>('Normal');
  indiceImagen = signal(0);
  pestana = signal<Pestana>('datos');
  confirmando = signal(false);
  eliminando = signal(false);
  private toqueX = 0;

  numero = formatoNumero;

  acento = computed(() => colorTipo(this.ficha()?.tipo_principal));
  esShiny = computed(() => this.variante() === 'Shiny');
  /** RQ-26: las imágenes mostradas dependen de la variante seleccionada. */
  imagenesVariante = computed(() =>
    this.ficha()?.variantes.find((v) => v.tipo_color === this.variante())?.imagenes ?? []);
  imagenActual = computed(() => this.imagenesVariante()[this.indiceImagen()]?.url_imagen ?? null);
  tieneSignificado = computed(() => this.ficha()?.nombres.some((n) => n.significado) ?? false);

  /** Lo que el ON DELETE CASCADE borrará junto con el Pokémon (se muestra en la alerta). */
  detallesBorrado = computed(() => {
    const f = this.ficha();
    if (!f) return [];
    const imagenes = f.variantes.reduce((total, v) => total + v.imagenes.length, 0);
    const n = (k: number, uno: string, varios: string) => `${k} ${k === 1 ? uno : varios}`;
    const d = [
      `${n(f.nombres.length, 'nombre', 'nombres')}: ${f.nombres.map((x) => x.nombre_idioma).join(', ')}`,
      `${n(f.tipos.length, 'tipo', 'tipos')}: ${f.tipos.map((t) => t.nombre_tipo).join(' / ')}`,
      f.ataques.length ? n(f.ataques.length, 'ataque asignado', 'ataques asignados') : '',
      f.habilidades.length ? n(f.habilidades.length, 'habilidad asignada', 'habilidades asignadas') : '',
      `${n(f.variantes.length, 'variante de color', 'variantes de color')}` + (imagenes ? ` con ${n(imagenes, 'imagen', 'imágenes')}` : ''),
      f.pokedex_regionales.length ? `Su número en ${n(f.pokedex_regionales.length, 'Pokédex regional', 'Pokédex regionales')}` : '',
    ].filter(Boolean);
    if (f.evoluciones.length > 1) d.push('Sus vínculos en la cadena evolutiva');
    return d;
  });

  ngOnInit(): void {
    // Se escucha el parámetro porque al ir a "siguiente" Angular reutiliza el componente.
    this.ruta.paramMap.pipe(takeUntilDestroyed(this.destroy)).subscribe((p) => {
      const n = Number(p.get('numero'));
      this.cargar(n);
    });
  }

  private cargar(numero: number): void {
    this.error.set('');
    this.api.ficha(numero).subscribe({
      next: (f) => {
        this.ficha.set(f);
        this.variante.set('Normal');   // la identidad no cambia, solo la apariencia
        this.indiceImagen.set(0);
        this.confirmando.set(false);
        window.scrollTo({ top: 0, behavior: 'smooth' });
      },
      error: (e) => { this.ficha.set(null); this.error.set(mensajeError(e)); },
    });
  }

  cambiarVariante(v: 'Normal' | 'Shiny'): void {
    this.variante.set(v);
    this.indiceImagen.set(0);
  }

  imagenFallida(): void {
    // Si una URL falla, se intenta la siguiente imagen de la misma variante.
    if (this.indiceImagen() < this.imagenesVariante().length - 1) this.indiceImagen.update((i) => i + 1);
  }

  ir(numero: number | null): void {
    if (numero) this.router.navigate(['/pokemon', numero]);
  }

  /** Se ejecuta SOLO después de que el usuario confirma en la alerta. */
  eliminar(): void {
    const f = this.ficha();
    if (!f) return;
    this.eliminando.set(true);
    this.api.eliminarPokemon(f.numero_nacional).subscribe({
      next: (r) => {
        this.router.navigate(['/pokedex'], { state: { aviso: r.mensaje } });
      },
      error: (e) => {
        this.eliminando.set(false);
        this.confirmando.set(false);
        this.error.set(mensajeError(e));
      },
    });
  }

  simboloGenero(g: string): string {
    return ({ Macho: '♂', Hembra: '♀', Ambos: '♂♀', 'Sin género': '⚲' } as Record<string, string>)[g] ?? '';
  }

  /** Mismo criterio que la consulta opcional B (CASE) del script 09. */
  clasePeso(kg: number): string {
    return kg < 10 ? 'Ligero' : kg < 100 ? 'Mediano' : 'Pesado';
  }

  irPokedex(r: NumeroRegional): void {
    this.router.navigate(['/regiones'], { queryParams: { pokedex: r.id_pokedex_regional } });
  }

  // ---- Navegación con teclado (escritorio) ----
  @HostListener('document:keydown', ['$event'])
  tecla(e: KeyboardEvent): void {
    if (this.confirmando()) return;
    if (['INPUT', 'SELECT', 'TEXTAREA'].includes((e.target as HTMLElement)?.tagName)) return;
    if (e.key === 'ArrowLeft') this.ir(this.ficha()?.anterior ?? null);
    if (e.key === 'ArrowRight') this.ir(this.ficha()?.siguiente ?? null);
  }

  // ---- Gesto de deslizar (celular, RQ-30) ----
  tocarInicio(e: TouchEvent): void { this.toqueX = e.changedTouches[0].clientX; }
  tocarFin(e: TouchEvent): void {
    const dx = e.changedTouches[0].clientX - this.toqueX;
    if (Math.abs(dx) < 70) return;              // umbral para no confundir con un toque
    this.ir(dx < 0 ? this.ficha()?.siguiente ?? null : this.ficha()?.anterior ?? null);
  }
}
