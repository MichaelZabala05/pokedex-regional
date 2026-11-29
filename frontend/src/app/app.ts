// Componente raíz: barra de navegación + zona donde se pintan las páginas.
// En escritorio la barra va arriba; en celular se convierte en barra
// inferior con iconos grandes al alcance del pulgar (RQ-30).
import { Component, inject } from '@angular/core';
import { toSignal } from '@angular/core/rxjs-interop';
import { ActivatedRoute, NavigationEnd, Router, RouterLink, RouterLinkActive, RouterOutlet } from '@angular/router';
import { filter, map } from 'rxjs';
import { Icono } from './shared/icono';

@Component({
  selector: 'app-root',
  imports: [RouterOutlet, RouterLink, RouterLinkActive, Icono],
  templateUrl: './app.html',
  styleUrl: './app.css',
})
export class App {
  private router = inject(Router);
  private ruta = inject(ActivatedRoute);

  /** La bienvenida (RQ-27) se muestra a pantalla completa, sin menú. */
  sinMenu = toSignal(
    this.router.events.pipe(
      filter((e) => e instanceof NavigationEnd),
      map(() => {
        let r = this.ruta.firstChild;
        while (r?.firstChild) r = r.firstChild;
        return !!r?.snapshot.data['sinMenu'];
      }),
    ),
    { initialValue: true },
  );

  enlaces = [
    { ruta: '/pokedex', texto: 'Pokédex', icono: 'pokedex' },
    { ruta: '/tipos', texto: 'Tipos', icono: 'tipos' },
    { ruta: '/ataques', texto: 'Ataques', icono: 'ataques' },
    { ruta: '/regiones', texto: 'Regiones', icono: 'regiones' },
    { ruta: '/estadisticas', texto: 'Estadísticas', icono: 'estadisticas' },
    { ruta: '/registrar', texto: 'Registrar', icono: 'registrar' },
  ];
}
