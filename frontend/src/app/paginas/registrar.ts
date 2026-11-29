// Formulario para CREAR (/registrar) y EDITAR (/editar/:numero) un Pokémon,
// más el registro del significado de un nombre.
// Las validaciones del formulario son solo ayuda al usuario: las reglas
// reales (número único, tipos y género válidos, altura y peso positivos,
// máximo 2 tipos) las hace cumplir la base de datos y la API devuelve su
// mensaje de error.
import { Component, OnInit, computed, inject, signal, ChangeDetectorRef } from '@angular/core';
import { FormsModule } from '@angular/forms';
import { ActivatedRoute, Router, RouterLink } from '@angular/router';
import { Api, mensajeError } from '../core/api';
import { DatosPokemon, Genero, Idioma, Tipo } from '../core/modelos';
import { formatoNumero } from '../core/colores-tipo';

@Component({
  selector: 'app-registrar',
  imports: [FormsModule, RouterLink],
  template: `
    <div class="contenedor">
      <header class="titulo-seccion">
        <h1>{{ modoEdicion() ? 'Editar Pokémon' : 'Registrar' }}</h1>
        <p>{{ modoEdicion() ? 'N.º ' + num(numeroEdicion()) : 'Agrega un Pokémon nuevo o el significado de un nombre' }}</p>
      </header>

      @if (errorCarga()) { <p class="error">{{ errorCarga() }}</p> }

      <div class="columnas" [class.una]="modoEdicion()">
        <form class="panel" (ngSubmit)="guardarPokemon()" #f1="ngForm">
          <h2>{{ modoEdicion() ? 'Datos del Pokémon' : 'Nuevo Pokémon' }}</h2>

          <div class="dos">
            <label>Número nacional
              <input class="campo numero" name="numero" type="number" min="1" max="9999" required
                     [disabled]="modoEdicion()" [(ngModel)]="datos.numero_nacional">
              @if (modoEdicion()) { <small class="ayuda">El número no se puede cambiar.</small> }</label>
            <label>Género
              <select class="campo" name="genero" required [(ngModel)]="datos.genero">
                <option value="" disabled>Elegir…</option>
                @for (g of generos(); track g.id_genero) { <option [value]="g.nombre_genero">{{ g.nombre_genero }}</option> }
              </select></label>
          </div>

          <label>Nombre <input class="campo" name="latino" required maxlength="40" [(ngModel)]="datos.nombre_latino"></label>

          <div class="dos">
            <label>Tipo principal
              <select class="campo" name="t1" required [(ngModel)]="datos.tipo_principal">
                <option value="" disabled>Elegir…</option>
                @for (t of tipos(); track t.id_tipo) { <option [value]="t.nombre_tipo">{{ t.nombre_tipo }}</option> }
              </select></label>
            <label>Tipo secundario
              <select class="campo" name="t2" [(ngModel)]="datos.tipo_secundario">
                <option value="">Ninguno</option>
                @for (t of tipos(); track t.id_tipo) {
                  @if (t.nombre_tipo !== datos.tipo_principal) { <option [value]="t.nombre_tipo">{{ t.nombre_tipo }}</option> }
                }
              </select></label>
          </div>

          <div class="dos">
            <label>Altura (m)
              <input class="campo" name="altura" type="number" min="0.1" max="999.9" step="0.1" required [(ngModel)]="datos.altura_m"></label>
            <label>Peso (kg)
              <input class="campo" name="peso" type="number" min="0.1" max="9999.9" step="0.1" required [(ngModel)]="datos.peso_kg"></label>
          </div>

          <label>Descripción
            <textarea class="campo area" name="descripcion" maxlength="500" [(ngModel)]="datos.descripcion"></textarea></label>

          <div class="botones">
            <button class="boton" [disabled]="f1.invalid || guardando()">
              {{ guardando() ? 'Guardando…' : (modoEdicion() ? 'Guardar cambios' : 'Registrar Pokémon') }}</button>
            @if (modoEdicion()) {
              <a class="boton secundario" [routerLink]="['/pokemon', numeroEdicion()]">Cancelar</a>
            }
          </div>
          @if (msg1(); as m) { <p [class]="m.ok ? 'exito' : 'error'">{{ m.texto }}
            @if (m.ok) { <a [routerLink]="['/pokemon', modoEdicion() ? numeroEdicion() : datos.numero_nacional]">Ver ficha</a> }</p> }
        </form>

        @if (!modoEdicion()) {
          <form class="panel" (ngSubmit)="guardarSignificado()" #f2="ngForm">
            <h2>Significado de un nombre</h2>
            <p class="nota">Si el nombre ya tenía un significado, se reemplaza por el nuevo.</p>
            <label>Número nacional <input class="campo numero" name="num2" type="number" min="1" max="9999" required [(ngModel)]="sig.numero_nacional"></label>
            <label>Idioma del nombre
              <select class="campo" name="idioma" required [(ngModel)]="sig.codigo_idioma">
                @for (i of idiomas(); track i.id_idioma) { <option [value]="i.codigo_idioma">{{ i.nombre_idioma }}</option> }
              </select></label>
            <label>Significado <textarea class="campo area" name="sig" required maxlength="255" [(ngModel)]="sig.significado"></textarea></label>
            <label>De dónde viene el nombre <input class="campo" name="origen" maxlength="255" [(ngModel)]="sig.origen_etimologico"
                   placeholder="Ej.: inglés pika + chu"></label>
            <div class="botones"><button class="boton oscuro" [disabled]="f2.invalid">Guardar significado</button></div>
            @if (msg2(); as m) { <p [class]="m.ok ? 'exito' : 'error'">{{ m.texto }}</p> }
          </form>
        }
      </div>
    </div>`,
  styles: `
    .columnas { display: grid; grid-template-columns: minmax(0, 7fr) minmax(0, 5fr); gap: 1rem; align-items: start; }
    .columnas.una { grid-template-columns: minmax(0, 680px); }
    form { display: grid; gap: .9rem; }
    h2 { margin-bottom: .25rem; }
    .dos { display: grid; grid-template-columns: 1fr 1fr; gap: .75rem; align-items: start; }
    .area { min-height: 96px; resize: vertical; }
    .nota { margin: -.25rem 0 0; color: var(--tinta-2); font-size: .9375rem; }
    .ayuda { color: var(--tinta-2); font-weight: 400; font-size: .8125rem; }
    .campo:disabled { opacity: .6; }
    .botones { display: flex; gap: .5rem; flex-wrap: wrap; margin-top: .25rem; }
    @media (max-width: 760px) { .columnas, .dos { grid-template-columns: 1fr; } }
  `,
})
export class Registrar implements OnInit {
  private api = inject(Api);
  private ruta = inject(ActivatedRoute);
  private router = inject(Router);
  // Los componentes de Angular 22 son OnPush por defecto: al reemplazar
  // "datos" (objeto normal, no signal) hay que avisar que la vista cambió.
  private cdr = inject(ChangeDetectorRef);

  tipos = signal<Tipo[]>([]);
  idiomas = signal<Idioma[]>([]);
  generos = signal<Genero[]>([]);
  numeroEdicion = signal<number | null>(null);
  modoEdicion = computed(() => this.numeroEdicion() !== null);
  guardando = signal(false);
  errorCarga = signal('');
  msg1 = signal<{ ok: boolean; texto: string } | null>(null);
  msg2 = signal<{ ok: boolean; texto: string } | null>(null);
  num = formatoNumero;

  datos: DatosPokemon = {
    numero_nacional: null, nombre_latino: '',
    tipo_principal: '', tipo_secundario: '', genero: '', altura_m: null, peso_kg: null, descripcion: '',
  };
  sig = { numero_nacional: null as number | null, codigo_idioma: 'es-419', significado: '', origen_etimologico: '' };

  ngOnInit(): void {
    this.api.tipos().subscribe((t) => this.tipos.set([...t].sort((a, b) => a.nombre_tipo.localeCompare(b.nombre_tipo))));
    this.api.idiomas().subscribe((i) => this.idiomas.set(i));
    this.api.generos().subscribe((g) => this.generos.set(g));

    const n = Number(this.ruta.snapshot.paramMap.get('numero'));
    if (n) {
      // EDITAR: se cargan los datos actuales en el formulario
      this.numeroEdicion.set(n);
      this.api.ficha(n).subscribe({
        next: (f) => {
          this.datos = {
            numero_nacional: f.numero_nacional,
            nombre_latino: f.nombre_latino ?? '',
            tipo_principal: f.tipo_principal ?? '', tipo_secundario: f.tipo_secundario ?? '',
            genero: f.nombre_genero, altura_m: f.altura_m, peso_kg: f.peso_kg, descripcion: f.descripcion ?? '',
          };
          this.cdr.markForCheck();
        },
        error: (e) => this.errorCarga.set(mensajeError(e)),
      });
    }

    const paraSignificado = Number(this.ruta.snapshot.queryParamMap.get('numero'));
    if (paraSignificado) this.sig.numero_nacional = paraSignificado;
  }

  guardarPokemon(): void {
    this.guardando.set(true);
    const n = this.numeroEdicion();
    const peticion = n !== null ? this.api.editarPokemon(n, this.datos) : this.api.crearPokemon(this.datos);
    peticion.subscribe({
      next: (r) => {
        this.guardando.set(false);
        this.msg1.set({ ok: true, texto: r.mensaje });
        if (n !== null) this.router.navigate(['/pokemon', n]);
      },
      error: (e) => { this.guardando.set(false); this.msg1.set({ ok: false, texto: mensajeError(e) }); },
    });
  }

  guardarSignificado(): void {
    this.api.registrarSignificado(this.sig).subscribe({
      next: (r) => this.msg2.set({ ok: true, texto: r.mensaje }),
      error: (e) => this.msg2.set({ ok: false, texto: mensajeError(e) }),
    });
  }
}
