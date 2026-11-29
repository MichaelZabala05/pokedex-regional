// RQ-27: pantalla de bienvenida. La Pokédex aparece cerrada; al abrirla,
// la tapa gira sobre la bisagra (CSS 3D) y deja ver la pantalla.
import { Component, OnInit, signal, inject } from '@angular/core';
import { Api } from '../core/api';
import { Router } from '@angular/router';

@Component({
  selector: 'app-bienvenida',
  template: `
    <main class="fondo">
      <div class="equipo" [class.abierto]="abriendo()">
        <!-- Interior: la pantalla que queda a la vista al abrir -->
        <section class="interior" aria-hidden="true">
          <div class="pantalla">
            <p class="saludo">Pokédex lista</p>
            <ul>
              <li><span class="numero">{{ resumen()?.pokemon ?? '----' }}</span> Pokémon</li>
              <li><span class="numero">{{ resumen()?.tipos ?? '--' }}</span> tipos</li>
              <li><span class="numero">{{ resumen()?.ataques ?? '---' }}</span> ataques</li>
              <li><span class="numero">{{ resumen()?.regiones ?? '--' }}</span> regiones</li>
            </ul>
          </div>
          <div class="botonera"><i></i><i></i><b></b></div>
        </section>

        <!-- Tapa -->
        <section class="tapa">
          <div class="cabeza">
            <span class="lente"></span>
            <span class="luces"><i></i><i></i><i></i></span>
          </div>
          <div class="ranura"></div>
          <h1>Pokédex<br>Regional</h1>
          <p class="sub">Todos los Pokémon, de Kanto a Paldea.</p>
          <button class="abrir" (click)="abrir()">Abrir la Pokédex</button>
        </section>
      </div>
    </main>`,
  styles: `
    .fondo {
      min-height: 100dvh; display: grid; place-items: center; padding: 24px 16px;
      background: var(--grafito);
      perspective: 2000px;
    }
    .equipo { position: relative; width: min(400px, 90vw); aspect-ratio: 5 / 7; transform-style: preserve-3d; }

    .tapa, .interior { position: absolute; inset: 0; border-radius: 10px 28px 28px 10px; }

    .tapa {
      z-index: 2; transform-origin: left center; backface-visibility: hidden;
      transition: transform 1s cubic-bezier(.65, .05, .3, 1);
      display: flex; flex-direction: column; padding: 1.75rem 1.75rem 1.75rem 2.4rem;
      background: var(--carcasa); color: #fff;
      box-shadow: inset 14px 0 0 var(--carcasa-oscura), 0 40px 70px rgba(0, 0, 0, .45);
    }
    .cabeza { display: flex; align-items: flex-start; gap: .9rem; }
    .lente {
      width: 78px; height: 78px; border-radius: 50%; border: 6px solid #fff;
      background: radial-gradient(circle at 35% 30%, #d4ecff 0 10%, var(--lente) 45%, #0b4f8f);
      box-shadow: 0 0 0 3px var(--carcasa-oscura);
    }
    .luces { display: flex; gap: 8px; margin-top: 6px; }
    .luces i { width: 14px; height: 14px; border-radius: 50%; background: #ff6b6b; box-shadow: inset 0 0 0 2px rgba(0,0,0,.2); }
    .luces i:nth-child(2) { background: #ffd23f; }
    .luces i:nth-child(3) { background: #4fd18b; }
    .ranura { height: 6px; margin: 1.5rem 0 0 -2.4rem; width: 62%; border-radius: 0 6px 6px 0; background: var(--carcasa-oscura); }

    h1 { margin-top: auto; font-size: clamp(2.75rem, 12vw, 3.75rem); line-height: .95; letter-spacing: -.03em; }
    .sub { margin: .75rem 0 1.5rem; color: rgba(255, 255, 255, .85); }
    .abrir {
      align-self: flex-start; min-height: 48px; padding: .7rem 1.4rem;
      border: 0; border-radius: 12px; background: #fff; color: var(--carcasa-oscura);
      font-family: var(--fuente-titulo); font-weight: 700; font-size: 1.0625rem;
    }
    .abrir:hover { background: var(--pantalla); }
    .abrir:focus-visible { outline-color: #fff; outline-offset: 3px; }

    .interior {
      display: flex; flex-direction: column; gap: 1.25rem; padding: 1.75rem;
      background: var(--carcasa-oscura);
      box-shadow: 0 40px 70px rgba(0, 0, 0, .45);
    }
    .pantalla {
      flex: 1; border-radius: 14px; padding: 1.5rem; border: 10px solid #2c3540;
      background: #d9f2e4; color: #123524;
    }
    .saludo { font-family: var(--fuente-titulo); font-weight: 700; font-size: 1.5rem; margin: 0 0 1rem; }
    ul { list-style: none; padding: 0; margin: 0; display: grid; gap: .5rem; font-size: 1.0625rem; }
    li .numero { display: inline-block; min-width: 3.6rem; font-size: 1.375rem; }
    .botonera { display: flex; gap: 10px; align-items: center; }
    .botonera i { width: 46px; height: 10px; border-radius: 5px; background: #2c3540; }
    .botonera b { margin-left: auto; width: 54px; height: 54px; border-radius: 50%; background: #2c3540; }

    .abierto .tapa { transform: rotateY(-160deg); }
  `,
})
export class Bienvenida implements OnInit {
  private router = inject(Router);
  private api = inject(Api);
  abriendo = signal(false);
  resumen = signal<{ pokemon: number; tipos: number; ataques: number; regiones: number } | null>(null);

  ngOnInit(): void {
    // Si la API no responde, la portada igual se muestra.
    this.api.resumen().subscribe({ next: (r) => this.resumen.set(r), error: () => {} });
  }

  abrir(): void {
    if (this.abriendo()) return;
    this.abriendo.set(true);
    // Se espera a que termine la animación de la tapa antes de entrar.
    setTimeout(() => this.router.navigate(['/pokedex']), 1300);
  }
}
