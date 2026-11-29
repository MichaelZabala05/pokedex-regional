// Listado principal de la Pokédex (sección 3 del documento):
//  - búsqueda por nombre (latino, japonés, romaji) o número
//  - filtros por VARIAS regiones a la vez, tipo, género y ataque
// Los filtros se combinan (Y lógico) y se guardan en la URL, así una
// búsqueda se puede recargar o compartir. Carga por páginas de 24.
import { Component, DestroyRef, OnInit, computed, inject, signal } from '@angular/core';
import { takeUntilDestroyed } from '@angular/core/rxjs-interop';
import { ActivatedRoute, Router, RouterLink } from '@angular/router';
import { Subject, debounceTime, distinctUntilChanged, switchMap } from 'rxjs';
import { Api, mensajeError } from '../core/api';
import { Ataque, FiltrosPokemon, Genero, PokemonResumen, Region, Tipo } from '../core/modelos';
import { colorTipo } from '../core/colores-tipo';
import { TarjetaPokemon } from '../shared/tarjeta-pokemon';

@Component({
  selector: 'app-pokedex-lista',
  imports: [TarjetaPokemon, RouterLink],
  template: `
    <div class="contenedor">
      <header class="titulo-seccion">
        <h1>Pokédex</h1>
        @if (!cargando() || pokemon().length) {
          <p><span class="numero">{{ total() }}</span> Pokémon {{ hayFiltros() ? 'encontrados' : 'registrados' }}</p>
        }
        <a class="boton nuevo" routerLink="/registrar">Registrar Pokémon</a>
      </header>

      <section class="panel filtros" aria-label="Búsqueda y filtros">
        <div class="buscador">
          <svg viewBox="0 0 24 24" width="20" height="20" aria-hidden="true" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"><circle cx="11" cy="11" r="7"/><path d="m20 20-3.5-3.5"/></svg>
          <input class="campo" type="search" [value]="texto()" (input)="escribir($any($event.target).value)"
                 placeholder="Nombre o número: Pikachu, ピカチュウ, Zenigame, 25" aria-label="Buscar Pokémon" maxlength="40">
        </div>

        <div class="grupo">
          <span class="etiqueta">Regiones</span>
          <div class="opciones" role="group" aria-label="Regiones">
            @for (r of regiones(); track r.id_region) {
              <button type="button" [class.activo]="regionesSel().includes(r.id_region)"
                      [attr.aria-pressed]="regionesSel().includes(r.id_region)"
                      (click)="alternarRegion(r.id_region)">{{ r.nombre_region }}</button>
            }
          </div>
        </div>

        <div class="fila">
          <label>Tipo
            <select class="campo" [value]="tipoSel() ?? ''" (change)="elegirTipo($any($event.target).value)">
              <option value="">Todos los tipos</option>
              <!-- [selected] por opción: las opciones llegan después que el filtro leído de la URL -->
              @for (t of tipos(); track t.id_tipo) { <option [value]="t.id_tipo" [selected]="t.id_tipo === tipoSel()">{{ t.nombre_tipo }}</option> }
            </select>
          </label>
          <label>Género
            <select class="campo" [value]="generoSel() ?? ''" (change)="elegirGenero($any($event.target).value)">
              <option value="">Todos</option>
              @for (g of generos(); track g.id_genero) { <option [value]="g.nombre_genero" [selected]="g.nombre_genero === generoSel()">{{ g.nombre_genero }}</option> }
            </select>
          </label>
          <label>Ataque que aprende
            @if (ataqueSel(); as a) {
              <span class="ataque-elegido">{{ a.nombre }}
                <button type="button" (click)="quitarAtaque()" aria-label="Quitar filtro de ataque">✕</button></span>
            } @else {
              <input class="campo" list="lista-ataques" placeholder="Lanzallamas, Surf…"
                     (input)="buscarAtaque($any($event.target).value)" (change)="elegirAtaque($any($event.target))">
              <datalist id="lista-ataques">
                @for (a of opcionesAtaque(); track a.id_ataque) { <option [value]="a.nombre_ataque"></option> }
              </datalist>
            }
          </label>
        </div>

        @if (hayFiltros()) {
          <button type="button" class="limpiar" (click)="limpiar()">Quitar todos los filtros</button>
        }
      </section>

      @if (aviso()) { <p class="exito aviso" role="status">{{ aviso() }} <button class="cerrar" (click)="aviso.set('')" aria-label="Cerrar">✕</button></p> }
      @if (error()) { <p class="error">{{ error() }}</p> }

      <section class="rejilla">
        @for (p of pokemon(); track p.id_pokemon) {
          <app-tarjeta-pokemon [numero]="p.numero_nacional" [nombre]="p.nombre_latino"
            [japones]="p.nombre_japones" [imagen]="p.imagen_normal"
            [tipo1]="p.tipo_principal" [tipo2]="p.tipo_secundario" />
        }
      </section>

      @if (cargando()) { <p class="estado">Cargando Pokémon…</p> }
      @if (!cargando() && pokemon().length === 0 && !error()) {
        <div class="vacio">
          <p>Ningún Pokémon cumple con estos filtros.</p>
          <button class="boton secundario" (click)="limpiar()">Quitar filtros</button>
        </div>
      }
      @if (pokemon().length < total() && !cargando()) {
        <div class="mas"><button class="boton oscuro" (click)="cargarMas()">Mostrar más</button>
          <span>{{ pokemon().length }} de {{ total() }}</span></div>
      }
    </div>`,
  styles: `
    .nuevo { margin-left: auto; }
    .filtros { display: grid; gap: 1rem; margin-bottom: 1.5rem; }
    .buscador { position: relative; }
    .buscador svg { position: absolute; left: .9rem; top: 50%; transform: translateY(-50%); color: var(--tinta-2); }
    .buscador .campo { padding-left: 2.6rem; min-height: 52px; font-size: 1.0625rem; }
    .grupo { display: grid; gap: .45rem; }
    .etiqueta { font-weight: 500; font-size: .9375rem; }
    .fila { display: grid; grid-template-columns: repeat(3, 1fr); gap: .75rem; }
    .ataque-elegido { display: flex; align-items: center; justify-content: space-between; gap: .5rem; min-height: 44px;
      padding: .5rem .9rem; border-radius: var(--r); background: var(--grafito); color: #fff; font-weight: 500; }
    .ataque-elegido button { border: 0; background: transparent; color: inherit; font-size: 1rem; }
    .limpiar { justify-self: start; border: 0; background: transparent; color: var(--carcasa); font-weight: 600;
      text-decoration: underline; text-underline-offset: 3px; padding: 0; }
    .vacio { text-align: center; padding: 2.5rem 0; color: var(--tinta-2); }
    .mas { display: flex; flex-direction: column; align-items: center; gap: .4rem; margin-top: 1.75rem; color: var(--tinta-2); font-size: .875rem; }
    .aviso { display: flex; justify-content: space-between; align-items: center; gap: .5rem; }
    .cerrar { border: 0; background: transparent; font-size: 1rem; color: inherit; }
    @media (max-width: 760px) {
      .fila { grid-template-columns: 1fr; }
      .nuevo { margin-left: 0; }
      .rejilla { grid-template-columns: repeat(2, minmax(0, 1fr)); }
    }
  `,
})
export class PokedexLista implements OnInit {
  private api = inject(Api);
  private ruta = inject(ActivatedRoute);
  private router = inject(Router);
  private destroy = inject(DestroyRef);
  private busqueda$ = new Subject<string>();
  private ataque$ = new Subject<string>();
  private solicitud = 0;   // para descartar respuestas viejas si el usuario cambia rápido los filtros

  pokemon = signal<PokemonResumen[]>([]);
  tipos = signal<Tipo[]>([]);
  regiones = signal<Region[]>([]);
  generos = signal<Genero[]>([]);
  opcionesAtaque = signal<Ataque[]>([]);

  texto = signal('');
  regionesSel = signal<number[]>([]);
  tipoSel = signal<number | null>(null);
  generoSel = signal<string | null>(null);
  ataqueSel = signal<{ id: number; nombre: string } | null>(null);

  total = signal(0);
  pagina = signal(1);
  cargando = signal(false);
  error = signal('');
  aviso = signal('');
  color = colorTipo;

  hayFiltros = computed(() => !!this.texto() || this.regionesSel().length > 0 || !!this.tipoSel()
    || !!this.generoSel() || !!this.ataqueSel());

  ngOnInit(): void {
    // Mensaje que deja la ficha después de eliminar un Pokémon
    this.aviso.set((history.state as { aviso?: string })?.aviso ?? '');

    this.api.tipos().subscribe({ next: (t) => this.tipos.set(t) });
    this.api.regiones().subscribe({ next: (r) => this.regiones.set(r) });
    this.api.generos().subscribe({ next: (g) => this.generos.set(g) });

    // Restaurar filtros desde la URL (?q=&regiones=1,7&tipo=&genero=&ataque=&an=)
    const qp = this.ruta.snapshot.queryParamMap;
    this.texto.set(qp.get('q') ?? '');
    this.regionesSel.set((qp.get('regiones') ?? '').split(',').filter(Boolean).map(Number));
    this.tipoSel.set(qp.get('tipo') ? Number(qp.get('tipo')) : null);
    this.generoSel.set(qp.get('genero'));
    if (qp.get('ataque')) this.ataqueSel.set({ id: Number(qp.get('ataque')), nombre: qp.get('an') ?? 'Ataque' });

    // Debounce: espera 300 ms sin teclear antes de consultar la API
    this.busqueda$.pipe(debounceTime(300), distinctUntilChanged(), takeUntilDestroyed(this.destroy))
      .subscribe(() => this.recargar());

    // Sugerencias de ataques mientras escribe (switchMap cancela la búsqueda anterior)
    this.ataque$.pipe(debounceTime(250), distinctUntilChanged(),
      switchMap((t) => this.api.ataques(t)), takeUntilDestroyed(this.destroy))
      .subscribe({ next: (a) => this.opcionesAtaque.set(a) });

    this.cargar(true);
  }

  escribir(valor: string): void {
    this.texto.set(valor.trim());
    this.busqueda$.next(valor.trim());
  }

  alternarRegion(id: number): void {
    this.regionesSel.update((sel) => sel.includes(id) ? sel.filter((x) => x !== id) : [...sel, id]);
    this.recargar();
  }

  elegirTipo(valor: string): void { this.tipoSel.set(valor ? Number(valor) : null); this.recargar(); }

  elegirGenero(valor: string): void { this.generoSel.set(valor || null); this.recargar(); }

  buscarAtaque(valor: string): void { if (valor.trim().length >= 2) this.ataque$.next(valor.trim()); }

  elegirAtaque(campo: HTMLInputElement): void {
    const a = this.opcionesAtaque().find((x) => x.nombre_ataque.toLowerCase() === campo.value.trim().toLowerCase());
    if (a) { this.ataqueSel.set({ id: a.id_ataque, nombre: a.nombre_ataque }); this.recargar(); }
  }

  quitarAtaque(): void { this.ataqueSel.set(null); this.recargar(); }

  limpiar(): void {
    this.texto.set(''); this.regionesSel.set([]); this.tipoSel.set(null);
    this.generoSel.set(null); this.ataqueSel.set(null);
    this.recargar();
  }

  cargarMas(): void {
    this.pagina.update((p) => p + 1);
    this.cargar(false);
  }

  private filtros(): FiltrosPokemon {
    return {
      q: this.texto(), regiones: this.regionesSel(), tipo: this.tipoSel(),
      genero: this.generoSel(), ataque: this.ataqueSel()?.id ?? null,
    };
  }

  private recargar(): void {
    const a = this.ataqueSel();
    this.router.navigate([], {
      replaceUrl: true,
      queryParams: {
        q: this.texto() || null,
        regiones: this.regionesSel().length ? this.regionesSel().join(',') : null,
        tipo: this.tipoSel(), genero: this.generoSel(),
        ataque: a?.id ?? null, an: a?.nombre ?? null,
      },
    });
    this.cargar(true);
  }

  private cargar(reiniciar: boolean): void {
    if (reiniciar) { this.pagina.set(1); this.pokemon.set([]); }
    const id = ++this.solicitud;
    this.cargando.set(true);
    this.api.listar(this.pagina(), this.filtros()).subscribe({
      next: (r) => {
        if (id !== this.solicitud) return;   // respuesta vieja: se ignora
        this.pokemon.update((lista) => [...lista, ...r.datos]);
        this.total.set(r.total);
        this.cargando.set(false);
        this.error.set('');
      },
      error: (e) => {
        if (id !== this.solicitud) return;
        this.error.set(mensajeError(e)); this.cargando.set(false);
      },
    });
  }
}
