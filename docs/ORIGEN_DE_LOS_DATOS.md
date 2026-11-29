# Origen y tratamiento de los datos — Pokédex Regional

Este documento responde tres preguntas para cada dato de la base:
**de dónde sale**, **por qué se usó esa fuente** y **cómo se transformó**
antes de llegar a la tabla.

## 1. Regla general

| Qué | De dónde | Cómo llega a la aplicación |
|---|---|---|
| Nombres, tipos, ataques, habilidades, género, regiones, Pokédex, evoluciones, medidas y descripciones | Archivos CSV públicos de PokeAPI (`github.com/PokeAPI/pokeapi`, carpeta `data/v2/csv`) | Convertidos **una sola vez** en los `INSERT` de `03_datos.sql`. La aplicación los lee de MySQL con `@Query`. |
| Significados de los nombres | Redactados por el autor | `04_significados.sql`, por el procedimiento `sp_registrar_significado`. |
| Variantes Normal y Shiny | Regla del modelo | Las crea el trigger `trg_pokemon_ai_variantes` al insertar cada Pokémon. |
| Auditoría de borrados | La base de datos | La escriben los triggers `trg_pokemon_bd_auditoria` y `trg_ataque_bd_auditoria`. |
| **Imágenes** | API pública de imágenes de PokeAPI (`raw.githubusercontent.com/PokeAPI/sprites`) | La tabla `imagen` guarda la **URL**; el navegador descarga el archivo. **Es lo único externo.** |

La aplicación no tiene datos escritos en el código ni consulta otra API:
las tipografías también van empaquetadas con la app (paquetes `@fontsource`),
así que la única petición fuera del proyecto es la de las imágenes.

## 2. Por qué PokeAPI

1. **Es la fuente abierta de referencia.** La usan la mayoría de proyectos
   Pokémon. Sus números nacionales y regionales coinciden con los juegos
   oficiales.
2. **Trae los nombres en español latino y en japonés.** Con eso se cumple el
   modelo multilenguaje sin traducir a mano.
3. **Está en CSV.** Cada archivo es una tabla, así que el paso a SQL es directo
   y se puede revisar línea por línea.
4. **Volumen real.** 1025 Pokémon, 765 ataques y 18 295 relaciones
   Pokémon–ataque. Con datos inventados, las consultas de agregación
   (`GROUP BY`, `RANK`, `INTERSECT`) no tendrían resultados que valga la pena
   analizar. El documento pide al menos 15 Pokémon por región, y la región con
   menos tiene 153.

## 3. Tratamiento tabla por tabla

| Tabla | Archivo de origen | Transformación aplicada |
|---|---|---|
| `genero` | Definido en el diseño | 4 valores: Macho, Hembra, Ambos, Sin género. |
| `pokemon.id_genero` | `pokemon_species.csv` → `gender_rate` | −1 → Sin género · 0 → Macho · 8 → Hembra · 1 a 7 → Ambos. |
| `idioma` | `languages.csv` | Solo 4 idiomas: es-419 (id 14), ja (katakana, id 1), ja-Latn (romaji, id 2), en (id 9). |
| `tipo` | `type_names.csv` | Nombre en español (idioma 7). Se excluyen los tipos especiales «???» y «Sombra». |
| `categoria_ataque` | `move_damage_classes.csv` | Traducido: physical → Físico, special → Especial, status → Estado. |
| `ataque` | `moves.csv`, `move_names.csv` | Nombre en español latino; si falta, en español; si falta, en inglés. Precisión 0 («nunca falla») → `NULL`. Poder vacío (ataques de estado) → `NULL`. |
| `habilidad` | `ability_names.csv`, `ability_flavor_text.csv` | Solo las que tiene algún Pokémon cargado. Descripción: la más reciente en español, recortada a 255 caracteres. |
| `metodo_evolucion` | `evolution_triggers.csv` | 18 métodos traducidos al español. |
| `region` | `regions.csv` | Nombre oficial en español latino (Unova = **Teselia**). Se agrega **Orre**: es una región oficial sin Pokédex, que sirve para la consulta 8 (faltantes con `LEFT JOIN`). |
| `pokemon` | `pokemon_species.csv`, `pokemon.csv` | Especies 1–1025 con su **forma por defecto**. Altura en decímetros ÷ 10 = metros; peso en hectogramos ÷ 10 = kg. |
| `pokemon.descripcion` | `pokemon_species_flavor_text.csv` | El texto en español de la versión más reciente, sin saltos de línea. Los 127 Pokémon más nuevos no tienen texto en español en la fuente, así que quedan en `NULL` (no se inventa). |
| `nombre_pokemon` | `pokemon_species_names.csv` | 4 nombres por Pokémon: 4100 filas. |
| `pokemon_tipo` | `pokemon_types.csv` | `slot` = `posicion_tipo`. Se insertan primero todas las posiciones 1 y luego las 2, por el trigger que impide un tipo 2 sin tipo 1. |
| `pokemon_ataque` | `pokemon_moves.csv` | Solo método 1 (subir de nivel). El mismo par se repite en la fuente por cada juego, MT o tutor; sin este filtro habría duplicados de significado. |
| `pokemon_habilidad` | `pokemon_abilities.csv` | `is_hidden` → `es_oculta`. Si una habilidad aparece como normal y como oculta, queda como normal. |
| `evolucion` | `pokemon_species.csv` (`evolves_from_species_id`), `pokemon_evolution.csv` | Una fila por evolución, con su método y su nivel mínimo cuando aplica. |
| `pokedex_regional` | `pokedexes.csv` | 32 Pokédex de 10 regiones, con nombre en español definido en el diseño. |
| `pokemon_pokedex_regional` | `pokemon_dex_numbers.csv` | Número del Pokémon en cada Pokédex: 6554 filas. **Así se materializa la relación N:M Pokémon–región.** |
| `subregion` | Definida en el diseño | 12 zonas (islas de Alola, zonas de Kalos, expansiones de Galar y Paldea, Terrario Arándano). |
| `pokemon_subregion` | Derivada de `pokemon_dex_numbers.csv` | Un Pokémon habita una subregión si aparece en la Pokédex propia de esa zona. Es un criterio que se puede verificar. |
| `imagen` | Patrón de URL de PokeAPI/sprites | 4 por Pokémon: ilustración oficial y sprite, en versión Normal y Shiny. |
| `significado_nombre` | Autor | 82 significados de los Pokémon iniciales e icónicos (relación 1:1 con su nombre). |

## 4. Cómo se carga

1. `01_estructura.sql` crea la base y las 22 tablas, primero los catálogos.
   Cada tabla y cada columna lleva un `COMMENT` con su descripción y su
   origen, así el diccionario de datos también se puede consultar en la base
   (`10_diccionario_datos.sql`).
2. `02_logica.sql` crea triggers, vistas, función y procedimientos, y el
   usuario `pokedex_app`, que solo puede hacer `SELECT` y `EXECUTE`.
3. `03_datos.sql` carga todo en **una sola transacción** (`START TRANSACTION … COMMIT`):
   o carga todo o no carga nada. Los `INSERT` van en lotes de 500 filas para
   no superar `max_allowed_packet`. Las imágenes usan una tabla temporal y un
   `JOIN` para resolver el `id_variante` que generó el trigger.
4. `04_significados.sql` usa el procedimiento almacenado, que si se corre dos
   veces actualiza en lugar de duplicar.

## 5. Controles de calidad

- `06_pruebas_restricciones.sql`: 25 sentencias que **deben fallar**
  (PK, FK, UNIQUE, CHECK y triggers).
- `07_verificacion_3fn.sql`: comprueba con consultas que cada dependencia
  funcional se cumple (0 violaciones).
- Conteos por tabla después de la carga (sección 6.3 del informe).
