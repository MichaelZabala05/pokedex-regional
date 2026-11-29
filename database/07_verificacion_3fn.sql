-- Proyecto final Bases de Datos I - Pokédex Regional
-- Michael Sebastian Zabala - 1000337313
-- Script 07: verificación de la normalización (3FN)
--
-- En el informe se explica la normalización en teoría. Con este script se
-- revisa con los datos ya cargados que de verdad se cumple:
--   A. Muestra las llaves de cada tabla (PK y UNIQUE).
--   B. Revisa que ninguna llave esté repetida. Todas deben dar 0.
--   C. Revisa los datos que se podrían contradecir. Todas deben dar 0.
--   D. Revisa que ninguna tabla guarde la región por fuera de donde va.
--      No debe devolver filas.
USE pokedex_nacional;
SET NAMES utf8mb4;

-- A. Llaves de cada tabla, sacadas de information_schema.
-- La PK y las UNIQUE son las llaves candidatas que se usaron en la
-- normalización.
SELECT tc.table_name                                   AS tabla,
       tc.constraint_type                              AS tipo_clave,
       GROUP_CONCAT(k.column_name ORDER BY k.ordinal_position) AS columnas
  FROM information_schema.table_constraints tc
  JOIN information_schema.key_column_usage k
    ON k.constraint_schema = tc.constraint_schema
   AND k.constraint_name   = tc.constraint_name
   AND k.table_name        = tc.table_name
 WHERE tc.constraint_schema = 'pokedex_nacional'
   AND tc.constraint_type IN ('PRIMARY KEY', 'UNIQUE')
 GROUP BY tc.table_name, tc.constraint_name, tc.constraint_type
 ORDER BY tc.table_name, tc.constraint_type;

-- B. Cada llave identifica una sola fila.
-- Si COUNT(*) - COUNT(DISTINCT llave) da más de 0, hay valores repetidos.
SELECT 'pokemon: numero_nacional -> id_pokemon' AS dependencia,
       COUNT(*) - COUNT(DISTINCT numero_nacional) AS violaciones FROM pokemon
UNION ALL SELECT 'nombre_pokemon: (id_pokemon, id_idioma) -> nombre',
       COUNT(*) - COUNT(DISTINCT id_pokemon, id_idioma) FROM nombre_pokemon
UNION ALL SELECT 'significado_nombre: id_nombre -> significado',
       COUNT(*) - COUNT(DISTINCT id_nombre) FROM significado_nombre
UNION ALL SELECT 'pokemon_tipo: (id_pokemon, posicion_tipo) -> id_tipo',
       COUNT(*) - COUNT(DISTINCT id_pokemon, posicion_tipo) FROM pokemon_tipo
UNION ALL SELECT 'variante_color: (id_pokemon, tipo_color) -> disponible',
       COUNT(*) - COUNT(DISTINCT id_pokemon, tipo_color) FROM variante_color
UNION ALL SELECT 'pokemon_pokedex_regional: (id_pokedex, numero_regional) -> id_pokemon',
       COUNT(*) - COUNT(DISTINCT id_pokedex_regional, numero_regional) FROM pokemon_pokedex_regional
UNION ALL SELECT 'subregion: (id_region, nombre_subregion) -> id_subregion',
       COUNT(*) - COUNT(DISTINCT id_region, nombre_subregion) FROM subregion
UNION ALL SELECT 'imagen: url_imagen -> formato_imagen',
       COUNT(*) - COUNT(DISTINCT url_imagen) FROM imagen
UNION ALL SELECT 'tipo: nombre_tipo -> id_tipo',
       COUNT(*) - COUNT(DISTINCT nombre_tipo) FROM tipo
UNION ALL SELECT 'ataque: nombre_ataque -> id_ataque',
       COUNT(*) - COUNT(DISTINCT nombre_ataque) FROM ataque
UNION ALL SELECT 'idioma: codigo_idioma -> id_idioma',
       COUNT(*) - COUNT(DISTINCT codigo_idioma) FROM idioma
UNION ALL SELECT 'region: nombre_region -> id_region',
       COUNT(*) - COUNT(DISTINCT nombre_region) FROM region
UNION ALL SELECT 'pokedex_regional: nombre_pokedex -> id_pokedex_regional',
       COUNT(*) - COUNT(DISTINCT nombre_pokedex) FROM pokedex_regional
UNION ALL SELECT 'genero: nombre_genero -> id_genero',
       COUNT(*) - COUNT(DISTINCT nombre_genero) FROM genero
UNION ALL SELECT 'categoria_ataque: nombre_categoria -> id_categoria',
       COUNT(*) - COUNT(DISTINCT nombre_categoria) FROM categoria_ataque
UNION ALL SELECT 'habilidad: nombre_habilidad -> id_habilidad',
       COUNT(*) - COUNT(DISTINCT nombre_habilidad) FROM habilidad
UNION ALL SELECT 'metodo_evolucion: nombre_metodo -> id_metodo',
       COUNT(*) - COUNT(DISTINCT nombre_metodo) FROM metodo_evolucion
UNION ALL SELECT 'evolucion: id_pokemon_evolucion -> id_pokemon_base, metodo, nivel',
       COUNT(*) - COUNT(DISTINCT id_pokemon_evolucion) FROM evolucion
UNION ALL SELECT 'pokemon_habilidad: (id_pokemon, id_habilidad) -> es_oculta',
       COUNT(*) - COUNT(DISTINCT id_pokemon, id_habilidad) FROM pokemon_habilidad;

-- C. Datos que se podrían contradecir entre sí.
-- C1. El formato de la imagen es igual a la extensión de la URL
SELECT 'imagen: formato distinto a la extensión' AS revision, COUNT(*) AS violaciones
  FROM imagen WHERE url_imagen NOT LIKE CONCAT('%.', formato_imagen)
-- C2. Ningún Pokémon tiene más de dos tipos ni tipo 2 sin tipo 1
UNION ALL
SELECT 'pokemon_tipo: más de 2 tipos', COUNT(*) FROM (
  SELECT id_pokemon FROM pokemon_tipo GROUP BY id_pokemon HAVING COUNT(*) > 2) x
UNION ALL
SELECT 'pokemon_tipo: secundario sin principal', COUNT(*) FROM pokemon_tipo s
 WHERE s.posicion_tipo = 2 AND NOT EXISTS (
       SELECT 1 FROM pokemon_tipo p WHERE p.id_pokemon = s.id_pokemon AND p.posicion_tipo = 1)
-- C3. Cada Pokémon tiene exactamente sus dos variantes
UNION ALL
SELECT 'variante_color: Pokémon sin sus 2 variantes', COUNT(*) FROM (
  SELECT p.id_pokemon FROM pokemon p LEFT JOIN variante_color v ON v.id_pokemon = p.id_pokemon
   GROUP BY p.id_pokemon HAVING COUNT(v.id_variante) <> 2) x;

-- D. La región solo puede estar en region, subregion y pokedex_regional.
-- Si otra tabla tuviera id_region sería una dependencia transitiva, porque
-- la región ya se puede sacar con un JOIN. No debe devolver filas.
SELECT table_name, column_name
  FROM information_schema.columns
 WHERE table_schema = 'pokedex_nacional'
   AND column_name = 'id_region'
   AND table_name NOT IN ('region', 'subregion', 'pokedex_regional')
   AND table_name NOT IN (SELECT table_name FROM information_schema.views
                           WHERE table_schema = 'pokedex_nacional')
   AND table_name NOT LIKE 'vw\_%';
