// Rutas de la aplicación. loadComponent = carga diferida: cada página se
// descarga solo cuando se visita (la app abre más rápido en celular).
import { Routes } from '@angular/router';
import { Bienvenida } from './paginas/bienvenida';

export const routes: Routes = [
  { path: '', component: Bienvenida, title: 'Pokédex Regional', data: { sinMenu: true } },           // RQ-27
  { path: 'pokedex', title: 'Pokédex Regional · Índice',
    loadComponent: () => import('./paginas/pokedex-lista').then((m) => m.PokedexLista) },          // RQ-28, RQ-29
  { path: 'pokemon/:numero', title: 'Pokédex Regional · Ficha',
    loadComponent: () => import('./paginas/ficha-pokemon').then((m) => m.FichaPokemonPagina) },    // RQ-5, RQ-9, RQ-12, RQ-16, RQ-24, RQ-26
  { path: 'tipos', title: 'Pokédex Regional · Tipos',
    loadComponent: () => import('./paginas/tipos').then((m) => m.Tipos) },                         // RQ-6, RQ-8
  { path: 'ataques', title: 'Pokédex Regional · Ataques',
    loadComponent: () => import('./paginas/ataques').then((m) => m.Ataques) },                     // RQ-10, RQ-13
  { path: 'regiones', title: 'Pokédex Regional · Regiones',
    loadComponent: () => import('./paginas/regiones').then((m) => m.Regiones) },                   // RQ-17 a RQ-22
  { path: 'registrar', title: 'Pokédex Regional · Registrar',
    loadComponent: () => import('./paginas/registrar').then((m) => m.Registrar) },                 // crear
  { path: 'editar/:numero', title: 'Pokédex Regional · Editar',
    loadComponent: () => import('./paginas/registrar').then((m) => m.Registrar) },                 // editar
  { path: 'estadisticas', title: 'Pokédex Regional · Estadísticas',
    loadComponent: () => import('./paginas/estadisticas').then((m) => m.Estadisticas) },           // consultas avanzadas
  { path: '**', redirectTo: 'pokedex' },
];
