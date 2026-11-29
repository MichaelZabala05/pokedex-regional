-- Proyecto final Bases de Datos I - Pokédex Regional
-- Michael Sebastian Zabala - 1000337313
-- Script 05: consultas por requerimiento
--
-- Por cada requerimiento de la matriz (RQ) hay al menos una consulta, para
-- comprobar que el modelo sí responde lo que se pidió. Para los ejemplos se
-- usaron Pokémon conocidos (Pikachu #25, Charizard #6, Mewtwo #150) porque
-- es fácil revisar si el resultado tiene sentido.
USE pokedex_nacional;
SET NAMES utf8mb4;

-- RQ-1: Pokémon registrados en la Pokédex Nacional
SELECT COUNT(*) AS total_pokemon, MIN(numero_nacional) AS primero, MAX(numero_nacional) AS ultimo
  FROM pokemon;

-- RQ-2: nombres de un Pokémon en todos sus idiomas
SELECT i.nombre_idioma, i.codigo_idioma, n.nombre
  FROM nombre_pokemon n
  JOIN idioma  i ON i.id_idioma  = n.id_idioma
  JOIN pokemon p ON p.id_pokemon = n.id_pokemon
 WHERE p.numero_nacional = 25;

-- RQ-3: significado y origen de los nombres de un Pokémon
SELECT nombre, nombre_idioma, significado, origen_etimologico
  FROM vw_nombres_significado
 WHERE numero_nacional = 1;

-- RQ-4: identificar un Pokémon por su número nacional
SELECT * FROM vw_pokemon_resumen WHERE numero_nacional = 150;

-- RQ-5: información general (número, nombres, significado y tipos)
SELECT r.numero_nacional, r.nombre_latino, r.nombre_japones,
       r.tipo_principal, r.tipo_secundario, s.significado
  FROM vw_pokemon_resumen r
  LEFT JOIN vw_nombres_significado s
         ON s.id_pokemon = r.id_pokemon AND s.codigo_idioma = 'es-419'
 WHERE r.numero_nacional = 6;

-- RQ-6: catálogo de tipos
SELECT id_tipo, nombre_tipo FROM tipo ORDER BY id_tipo;

-- RQ-7: tipos de un Pokémon con su posición
SELECT t.nombre_tipo, pt.posicion_tipo
  FROM pokemon_tipo pt JOIN tipo t ON t.id_tipo = pt.id_tipo
 WHERE pt.id_pokemon = (SELECT id_pokemon FROM pokemon WHERE numero_nacional = 6)
 ORDER BY pt.posicion_tipo;

-- RQ-8: Pokémon de un tipo, como principal o secundario
SELECT numero_nacional, nombre_latino, rol_tipo
  FROM vw_pokemon_por_tipo
 WHERE nombre_tipo = 'Dragón'
 ORDER BY numero_nacional;

-- RQ-8 (extra): cuántos Pokémon hay de cada tipo
SELECT nombre_tipo,
       SUM(posicion_tipo = 1) AS como_principal,
       SUM(posicion_tipo = 2) AS como_secundario,
       COUNT(*)               AS total
  FROM vw_pokemon_por_tipo
 GROUP BY nombre_tipo
 ORDER BY total DESC;

-- RQ-9: es de la interfaz. Usa la misma consulta del RQ-7 y Angular muestra
-- distinto el tipo principal y el secundario.

-- RQ-10: catálogo de ataques (con LIMIT porque son 765)
SELECT id_ataque, nombre_ataque FROM ataque ORDER BY nombre_ataque LIMIT 20;

-- RQ-11 / RQ-12: ataques de un Pokémon
SELECT a.nombre_ataque
  FROM pokemon_ataque pa JOIN ataque a ON a.id_ataque = pa.id_ataque
 WHERE pa.id_pokemon = (SELECT id_pokemon FROM pokemon WHERE numero_nacional = 25)
 ORDER BY a.nombre_ataque;

-- RQ-13: Pokémon que aprenden un ataque
SELECT r.numero_nacional, r.nombre_latino
  FROM ataque a
  JOIN pokemon_ataque pa    ON pa.id_ataque = a.id_ataque
  JOIN vw_pokemon_resumen r ON r.id_pokemon = pa.id_pokemon
 WHERE a.nombre_ataque = 'Lanzallamas'
 ORDER BY r.numero_nacional;

-- RQ-14: variantes de color de un Pokémon (mismo número nacional)
SELECT p.numero_nacional, v.tipo_color, v.disponible
  FROM variante_color v JOIN pokemon p ON p.id_pokemon = v.id_pokemon
 WHERE p.numero_nacional = 6;

-- RQ-15: ¿tiene variante Shiny disponible?
SELECT p.numero_nacional,
       EXISTS (SELECT 1 FROM variante_color v
                WHERE v.id_pokemon = p.id_pokemon
                  AND v.tipo_color = 'Shiny' AND v.disponible) AS tiene_shiny
  FROM pokemon p WHERE p.numero_nacional = 6;

-- RQ-16 / RQ-25 / RQ-26: imágenes de la variante seleccionada
SELECT v.tipo_color, i.url_imagen, i.formato_imagen
  FROM imagen i
  JOIN variante_color v ON v.id_variante = i.id_variante
  JOIN pokemon p        ON p.id_pokemon  = v.id_pokemon
 WHERE p.numero_nacional = 6 AND v.tipo_color = 'Shiny'
 ORDER BY i.id_imagen;

-- RQ-17: regiones
SELECT id_region, nombre_region FROM region ORDER BY id_region;

-- RQ-18: subregiones con su región principal
SELECT r.nombre_region, s.nombre_subregion
  FROM subregion s JOIN region r ON r.id_region = s.id_region
 ORDER BY r.id_region, s.nombre_subregion;

-- RQ-19: Pokédex regionales por región
SELECT r.nombre_region, COUNT(pd.id_pokedex_regional) AS cantidad_pokedex,
       GROUP_CONCAT(pd.nombre_pokedex ORDER BY pd.id_pokedex_regional SEPARATOR ' | ') AS pokedex
  FROM region r LEFT JOIN pokedex_regional pd ON pd.id_region = r.id_region
 GROUP BY r.id_region, r.nombre_region;

-- RQ-20: número regional vs. nacional de un Pokémon en cada Pokédex
SELECT nombre_pokedex, numero_regional, numero_nacional
  FROM vw_pokemon_por_region
 WHERE numero_nacional = 25;

-- RQ-21: Pokémon de una región (número nacional y regional)
SELECT nombre_pokedex, numero_regional, numero_nacional, nombre_latino
  FROM vw_pokemon_por_region
 WHERE nombre_region = 'Johto'
 ORDER BY id_pokedex_regional, numero_regional
 LIMIT 30;

-- RQ-22: Pokémon de una subregión con su región principal
SELECT nombre_subregion, region_principal, numero_nacional, nombre_latino
  FROM vw_pokemon_por_subregion
 WHERE nombre_subregion = 'Corona Nevada'
 ORDER BY numero_nacional;

-- RQ-23 / RQ-24 (voces): no se hicieron. El documento final del proyecto no
-- pide audio, entonces se quitó la tabla voz del modelo.

-- RQ-28: búsqueda por nombre en español, en japonés (katakana o romaji) o por número
CALL sp_buscar_pokemon('char');     -- parcial por nombre latino
CALL sp_buscar_pokemon('ピカ');      -- parcial por nombre japonés
CALL sp_buscar_pokemon('Zenigame'); -- romaji
CALL sp_buscar_pokemon('#150');     -- exacta por número
