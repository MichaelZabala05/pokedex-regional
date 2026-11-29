-- Proyecto final Bases de Datos I - Pokédex Regional
-- Michael Sebastian Zabala - 1000337313
-- Script 09: consultas avanzadas (sección 7 del documento)
--
-- Son las 12 técnicas que pide el documento y 3 opcionales. En cada una
-- se dejó la pregunta que responde, en qué parte de la aplicación se usa,
-- la técnica y por qué se escogió esa técnica.
-- Necesita MySQL 8.0.31 o superior por el INTERSECT de la consulta 10.
USE pokedex_nacional;
SET NAMES utf8mb4;

-- Consulta 1: Pokémon con sus tipos y sus regiones
-- Pregunta: ¿qué tipos tiene cada Pokémon y en qué regiones aparece?
-- Se usa en: el listado principal (cada tarjeta muestra nombre, tipos y región).
-- Técnica: JOIN de 3 o más tablas (aquí son 8).
-- Por qué: por la normalización el nombre, los tipos y las regiones quedaron
-- en tablas distintas, y con el JOIN se vuelven a juntar sin tener nada
-- guardado dos veces. GROUP_CONCAT pone los tipos y las regiones de cada
-- Pokémon en una sola fila.
SELECT p.numero_nacional,
       n.nombre                                                         AS pokemon,
       GROUP_CONCAT(DISTINCT t.nombre_tipo ORDER BY pt.posicion_tipo SEPARATOR ' / ') AS tipos,
       GROUP_CONCAT(DISTINCT rg.nombre_region ORDER BY rg.id_region SEPARATOR ', ')    AS regiones
  FROM pokemon p
  JOIN nombre_pokemon n             ON n.id_pokemon = p.id_pokemon
  JOIN idioma i                     ON i.id_idioma = n.id_idioma AND i.codigo_idioma = 'es-419'
  JOIN pokemon_tipo pt              ON pt.id_pokemon = p.id_pokemon
  JOIN tipo t                       ON t.id_tipo = pt.id_tipo
  JOIN pokemon_pokedex_regional ppr ON ppr.id_pokemon = p.id_pokemon
  JOIN pokedex_regional pd          ON pd.id_pokedex_regional = ppr.id_pokedex_regional
  JOIN region rg                    ON rg.id_region = pd.id_region
 WHERE p.numero_nacional BETWEEN 1 AND 15
 GROUP BY p.numero_nacional, n.nombre
 ORDER BY p.numero_nacional;

-- Consulta 2: Pokémon de las regiones que escoja el usuario
-- Pregunta: ¿qué Pokémon hay en Kanto o en Alola?
-- Se usa en: el filtro de regiones del listado, donde se pueden marcar varias.
-- Técnica: filtro con IN.
-- Por qué: IN recibe una lista de cualquier tamaño, que es lo que llega
-- cuando el usuario marca una, dos o más regiones. DISTINCT es para que un
-- Pokémon que está en las dos regiones no salga repetido.
SELECT DISTINCT r.numero_nacional, r.nombre_latino, r.tipo_principal, r.tipo_secundario
  FROM vw_pokemon_resumen r
  JOIN vw_pokemon_region pr ON pr.id_pokemon = r.id_pokemon
 WHERE pr.nombre_region IN ('Kanto', 'Alola')
 ORDER BY r.numero_nacional
 LIMIT 25;

-- Consulta 3: ataques de un Pokémon, del más fuerte al más débil
-- Pregunta: ¿qué ataques puede aprender Pikachu y cuál es el más fuerte?
-- Se usa en: la ficha del Pokémon, en la tabla de ataques.
-- Técnica: JOIN y ORDER BY.
-- Por qué: ORDER BY poder DESC deja primero el más fuerte. Los ataques de
-- estado tienen poder NULL y MySQL pone los NULL de primeros; con
-- "a.poder IS NULL" al inicio del ORDER BY esos quedan al final.
SELECT a.nombre_ataque, t.nombre_tipo AS tipo, c.nombre_categoria AS categoria,
       a.poder, a.precision_ataque AS `precision`
  FROM pokemon p
  JOIN pokemon_ataque pa  ON pa.id_pokemon = p.id_pokemon
  JOIN ataque a           ON a.id_ataque = pa.id_ataque
  JOIN tipo t             ON t.id_tipo = a.id_tipo
  JOIN categoria_ataque c ON c.id_categoria = a.id_categoria
 WHERE p.numero_nacional = 25
 ORDER BY a.poder IS NULL, a.poder DESC, a.nombre_ataque;

-- Consulta 4: Pokémon según su género
-- Pregunta: ¿cuántos Pokémon hay de cada género y cuáles no tienen género?
-- Se usa en: el filtro por género del listado y en la ficha.
-- Técnica: filtro por género con JOIN al catálogo genero.
-- Por qué: como el género es un catálogo, se compara contra un valor que
-- sí existe y no contra un texto que pudo quedar mal escrito.
SELECT g.nombre_genero, COUNT(*) AS cantidad
  FROM pokemon p JOIN genero g ON g.id_genero = p.id_genero
 GROUP BY g.id_genero, g.nombre_genero
 ORDER BY g.id_genero;

SELECT r.numero_nacional, r.nombre_latino, r.nombre_genero
  FROM vw_pokemon_resumen r
  JOIN pokemon p ON p.id_pokemon = r.id_pokemon
  JOIN genero g  ON g.id_genero = p.id_genero
 WHERE g.nombre_genero = 'Sin género'
 ORDER BY r.numero_nacional
 LIMIT 20;

-- Consulta 5: tipos con más de N Pokémon en cada región
-- Pregunta: en cada región, ¿qué tipos tienen más de 30 Pokémon?
-- Se usa en: la página de Estadísticas (tipos dominantes por región).
-- Técnica: GROUP BY con HAVING.
-- Por qué: WHERE filtra las filas antes de agrupar y HAVING filtra los
-- grupos después de contarlos. Como la condición es sobre el COUNT, tiene
-- que ir en HAVING. Se usa COUNT(DISTINCT) para no contar dos veces a un
-- Pokémon que está en dos Pokédex de la misma región.
SELECT rg.nombre_region, t.nombre_tipo, COUNT(DISTINCT pt.id_pokemon) AS cantidad
  FROM region rg
  JOIN vw_pokemon_region pr ON pr.id_region = rg.id_region
  JOIN pokemon_tipo pt      ON pt.id_pokemon = pr.id_pokemon
  JOIN tipo t               ON t.id_tipo = pt.id_tipo
 GROUP BY rg.id_region, rg.nombre_region, t.id_tipo, t.nombre_tipo
HAVING COUNT(DISTINCT pt.id_pokemon) > 30
 ORDER BY rg.id_region, cantidad DESC;

-- Consulta 6: Pokémon con más ataques que el promedio
-- Pregunta: ¿qué Pokémon aprenden más ataques que el promedio?
-- Se usa en: la página de Estadísticas (los más versátiles).
-- Técnica: subconsulta en el WHERE, junto con la función fn_cantidad_ataques.
-- Por qué: el promedio sale de toda la tabla, entonces se calcula en una
-- subconsulta y cada Pokémon se compara contra ese valor.
SELECT r.numero_nacional, r.nombre_latino, fn_cantidad_ataques(r.id_pokemon) AS ataques
  FROM vw_pokemon_resumen r
 WHERE fn_cantidad_ataques(r.id_pokemon) > (
         SELECT AVG(x.total)
           FROM (SELECT COUNT(*) AS total FROM pokemon_ataque GROUP BY id_pokemon) x)
 ORDER BY ataques DESC
 LIMIT 15;

-- Consulta 7: Pokémon que no tienen evolución
-- Pregunta: ¿qué Pokémon ya no pueden evolucionar más?
-- Se usa en: la página de Estadísticas y en la cadena evolutiva de la ficha.
-- Técnica: NOT EXISTS.
-- Por qué: NOT EXISTS para apenas encuentra una fila, y a diferencia de
-- NOT IN no da resultados raros si la subconsulta trae algún NULL.
SELECT r.numero_nacional, r.nombre_latino, r.tipo_principal
  FROM vw_pokemon_resumen r
 WHERE NOT EXISTS (SELECT 1 FROM evolucion e WHERE e.id_pokemon_base = r.id_pokemon)
 ORDER BY r.numero_nacional
 LIMIT 20;

-- Consulta 8: regiones que no tienen Pokémon
-- Pregunta: ¿qué regiones del catálogo no tienen ningún Pokémon?
-- Se usa en: la página de Estadísticas (control de datos faltantes).
-- Técnica: LEFT JOIN para encontrar lo que falta.
-- Por qué: el LEFT JOIN deja todas las regiones aunque no tengan pareja; las
-- que no tienen Pokémon quedan con NULL y se filtran con IS NULL. Con un
-- JOIN normal esas regiones no saldrían. Debe salir Orre.
SELECT rg.id_region, rg.nombre_region
  FROM region rg
  LEFT JOIN pokedex_regional pd          ON pd.id_region = rg.id_region
  LEFT JOIN pokemon_pokedex_regional ppr ON ppr.id_pokedex_regional = pd.id_pokedex_regional
 WHERE ppr.id_pokemon IS NULL;

-- Consulta 9: cantidad, peso promedio y ataque más fuerte por tipo
-- Pregunta: por cada tipo, ¿cuántos Pokémon hay, cuánto pesan en promedio
-- y cuál es su ataque más fuerte?
-- Se usa en: la página de Estadísticas (resumen por tipo).
-- Técnica: funciones de agregación (COUNT, AVG y MAX).
-- Por qué: lo de los Pokémon y lo de los ataques se cuenta por separado en
-- dos subconsultas y luego se unen. Si se hacía todo en un solo JOIN, cada
-- Pokémon se multiplicaba por cada ataque y el promedio quedaba mal.
SELECT t.nombre_tipo,
       pk.cantidad_pokemon,
       pk.peso_promedio_kg,
       at.poder_maximo,
       (SELECT a.nombre_ataque FROM ataque a
         WHERE a.id_tipo = t.id_tipo AND a.poder = at.poder_maximo
         ORDER BY a.nombre_ataque LIMIT 1)                     AS ataque_mas_poderoso
  FROM tipo t
  JOIN (SELECT pt.id_tipo, COUNT(*) AS cantidad_pokemon, ROUND(AVG(p.peso_kg), 1) AS peso_promedio_kg
          FROM pokemon_tipo pt JOIN pokemon p ON p.id_pokemon = pt.id_pokemon
         GROUP BY pt.id_tipo) pk ON pk.id_tipo = t.id_tipo
  LEFT JOIN (SELECT id_tipo, MAX(poder) AS poder_maximo FROM ataque GROUP BY id_tipo) at
         ON at.id_tipo = t.id_tipo
 ORDER BY pk.cantidad_pokemon DESC;

-- Consulta 10: Pokémon que están en dos regiones a la vez
-- Pregunta: ¿qué Pokémon están en Kanto y también en Johto?
-- Se usa en: la página de Estadísticas (Pokémon compartidos entre regiones).
-- Técnica: INTERSECT (desde MySQL 8.0.31).
-- Por qué: INTERSECT devuelve solo lo que está en los dos resultados, que
-- es justo lo que pregunta "en A y también en B".
SELECT r.numero_nacional, r.nombre_latino
  FROM vw_pokemon_resumen r
 WHERE r.id_pokemon IN (
        SELECT id_pokemon FROM vw_pokemon_region WHERE nombre_region = 'Kanto'
        INTERSECT
        SELECT id_pokemon FROM vw_pokemon_region WHERE nombre_region = 'Johto')
 ORDER BY r.numero_nacional
 LIMIT 25;

-- Consulta 11: cadena de evolución completa de un Pokémon
-- Pregunta: ¿cuál es la cadena evolutiva completa de Charmeleon (#5)?
-- Se usa en: la ficha del Pokémon, en la cadena evolutiva.
-- Técnica: CTE recursiva (WITH RECURSIVE).
-- Por qué: la evolución es una relación de la tabla consigo misma y la
-- cadena puede tener 1, 2 o 3 etapas, o varias ramas como Eevee. No se sabe
-- cuántos JOIN harían falta, y la CTE recursiva recorre los niveles que
-- haya. Primero sube hasta el Pokémon base y después baja por todas las
-- ramas guardando la etapa.
WITH RECURSIVE
  ancestros AS (                      -- parte 1: sube desde el Pokémon hasta el base
    SELECT p.id_pokemon, 0 AS saltos
      FROM pokemon p WHERE p.numero_nacional = 5
    UNION ALL
    SELECT e.id_pokemon_base, a.saltos + 1
      FROM ancestros a JOIN evolucion e ON e.id_pokemon_evolucion = a.id_pokemon
  ),
  raiz AS (
    SELECT id_pokemon FROM ancestros ORDER BY saltos DESC LIMIT 1
  ),
  cadena AS (                         -- parte 2: baja desde el base por todas las ramas
    SELECT r.id_pokemon, CAST(NULL AS UNSIGNED) AS id_preevolucion, 1 AS etapa,
           CAST(NULL AS CHAR(60)) AS metodo, CAST(NULL AS UNSIGNED) AS nivel_minimo
      FROM raiz r
    UNION ALL
    SELECT e.id_pokemon_evolucion, e.id_pokemon_base, c.etapa + 1, m.nombre_metodo, e.nivel_minimo
      FROM cadena c
      JOIN evolucion e        ON e.id_pokemon_base = c.id_pokemon
      JOIN metodo_evolucion m ON m.id_metodo = e.id_metodo
  )
SELECT c.etapa, r.numero_nacional, r.nombre_latino, pre.nombre_latino AS evoluciona_de,
       c.metodo, c.nivel_minimo
  FROM cadena c
  JOIN vw_pokemon_resumen r        ON r.id_pokemon = c.id_pokemon
  LEFT JOIN vw_pokemon_resumen pre ON pre.id_pokemon = c.id_preevolucion
 ORDER BY c.etapa, r.numero_nacional;

-- Consulta 12: ranking de ataques por poder en cada tipo
-- Pregunta: ¿cuáles son los 3 ataques más fuertes de cada tipo?
-- Se usa en: la página de Estadísticas (top 3 de ataques por tipo).
-- Técnica: función de ventana RANK() OVER (PARTITION BY ... ORDER BY ...).
-- Por qué: PARTITION BY empieza el ranking de nuevo en cada tipo, y RANK
-- le da el mismo puesto a los empates (si dos ataques tienen 150 los dos
-- quedan de primeros). Con GROUP BY no se podría dejar cada ataque en su
-- propia fila. Usa el índice ix_ataque_tipo_poder.
SELECT nombre_tipo, puesto, nombre_ataque, poder
  FROM (SELECT t.nombre_tipo, a.nombre_ataque, a.poder,
               RANK() OVER (PARTITION BY a.id_tipo ORDER BY a.poder DESC) AS puesto
          FROM ataque a JOIN tipo t ON t.id_tipo = a.id_tipo
         WHERE a.poder IS NOT NULL) ranking
 WHERE puesto <= 3
 ORDER BY nombre_tipo, puesto, nombre_ataque;

-- ---------------------------------------------------------------------
-- CONSULTAS OPCIONALES
-- ---------------------------------------------------------------------

-- Opcional A: consulta sobre una vista
-- Pregunta: ¿cuántos ataques físicos, especiales y de estado tiene Charizard?
-- Se usa en: la ficha del Pokémon (resumen de la tabla de ataques).
SELECT categoria, COUNT(*) AS cantidad
  FROM vw_ataques_pokemon
 WHERE id_pokemon = (SELECT id_pokemon FROM pokemon WHERE numero_nacional = 6)
 GROUP BY categoria;

-- Opcional B: CASE
-- Pregunta: clasificar los Pokémon por su peso.
-- Se usa en: la ficha del Pokémon (etiqueta Ligero, Mediano o Pesado).
SELECT r.numero_nacional, r.nombre_latino, r.peso_kg,
       CASE
         WHEN r.peso_kg < 10  THEN 'Ligero'
         WHEN r.peso_kg < 100 THEN 'Mediano'
         ELSE 'Pesado'
       END AS clase_peso
  FROM vw_pokemon_resumen r
 WHERE r.numero_nacional BETWEEN 1 AND 15
 ORDER BY r.numero_nacional;

-- Opcional C: subconsulta correlacionada
-- Pregunta: ¿cuál es el Pokémon más pesado de cada tipo principal?
-- La subconsulta se ejecuta una vez por cada fila de afuera, porque usa
-- el pt.id_tipo de esa fila.
SELECT t.nombre_tipo, r.nombre_latino, p.peso_kg
  FROM pokemon p
  JOIN pokemon_tipo pt      ON pt.id_pokemon = p.id_pokemon AND pt.posicion_tipo = 1
  JOIN tipo t               ON t.id_tipo = pt.id_tipo
  JOIN vw_pokemon_resumen r ON r.id_pokemon = p.id_pokemon
 WHERE p.peso_kg = (SELECT MAX(p2.peso_kg)
                      FROM pokemon p2
                      JOIN pokemon_tipo pt2 ON pt2.id_pokemon = p2.id_pokemon AND pt2.posicion_tipo = 1
                     WHERE pt2.id_tipo = pt.id_tipo)
 ORDER BY p.peso_kg DESC;
