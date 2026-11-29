-- Proyecto final Bases de Datos I - Pokédex Regional
-- Michael Sebastian Zabala - 1000337313
-- Script 06: pruebas de restricciones
--
-- Todas las sentencias de este archivo tienen que fallar. La idea es probar
-- que cada regla la cumple la base de datos y no solo la interfaz: si una de
-- estas sentencias funcionara, la regla no estaría bien hecha.
-- Al lado de cada una está el error que debería salir.
-- En Workbench se ejecutan una por una (Ctrl + Enter). Desde consola:
--   mysql -u root -p --force < 06_pruebas_restricciones.sql
-- (--force hace que siga con la siguiente después de cada error)
USE pokedex_nacional;
SET NAMES utf8mb4;

-- RQ-1 / RQ-4: número nacional repetido. Error: Duplicate entry (uq_pokemon_numero)
-- Van todas las columnas obligatorias para que el único problema sea el número 25.
INSERT INTO pokemon (numero_nacional, id_genero, altura_m, peso_kg) VALUES (25, 3, 0.4, 6.0);

-- RQ-1: cambiar el número nacional. Error: lo detiene el trigger T3
UPDATE pokemon SET numero_nacional = 9000 WHERE numero_nacional = 25;

-- RQ-2: segundo nombre en el mismo idioma. Error: Duplicate entry (uq_nombre_pokemon_idioma)
INSERT INTO nombre_pokemon (id_pokemon, id_idioma, nombre)
SELECT p.id_pokemon, i.id_idioma, 'Pikachu2'
  FROM pokemon p, idioma i WHERE p.numero_nacional = 25 AND i.codigo_idioma = 'es-419';

-- RQ-3: segundo significado para el mismo nombre. Error: Duplicate entry (uq_significado_nombre)
INSERT INTO significado_nombre (id_nombre, significado)
SELECT id_nombre, 'Otro significado' FROM significado_nombre LIMIT 1;

-- RQ-6: tipo repetido. Error: Duplicate entry (uq_tipo_nombre)
INSERT INTO tipo (nombre_tipo) VALUES ('Fuego');

-- RQ-7: tipo en posición 3. Error: Check constraint 'ck_pokemon_tipo_posicion' is violated
INSERT INTO pokemon_tipo VALUES (25, 1, 3);

-- RQ-7: tercer tipo en una posición que ya está ocupada. Error: Duplicate entry (uq_pokemon_tipo_posicion)
INSERT INTO pokemon_tipo VALUES (6, 1, 2);

-- RQ-7: el mismo tipo dos veces. Error: Duplicate entry (PRIMARY)
INSERT INTO pokemon_tipo VALUES (25, 13, 2);

-- RQ-10: ataque repetido. Error: Duplicate entry (uq_ataque_nombre)
-- Van todas las columnas obligatorias para que el único problema sea el nombre.
INSERT INTO ataque (nombre_ataque, id_tipo, id_categoria, poder, precision_ataque) VALUES ('Tacleada', 1, 1, 40, 100);

-- RQ-14: color que no es Normal ni Shiny. Error: Check constraint is violated
INSERT INTO variante_color (id_pokemon, tipo_color) VALUES (25, 'Dorado');

-- RQ-14 / RQ-15: segunda variante Shiny. Error: Duplicate entry (uq_variante_pokemon_color)
INSERT INTO variante_color (id_pokemon, tipo_color) VALUES (25, 'Shiny');

-- RQ-20: número regional repetido en la misma Pokédex. Error: Duplicate entry
-- Chikorita no está en la Pokédex de Kanto, pero el 25 de esa Pokédex ya es Pikachu.
INSERT INTO pokemon_pokedex_regional VALUES (152, 1, 25);

-- Integridad referencial: Pokémon que no existe. Error: foreign key constraint fails
INSERT INTO variante_color (id_pokemon, tipo_color, disponible) VALUES (99999, 'Normal', TRUE);

-- Integridad referencial: borrar un tipo que se está usando. Error: lo impide el RESTRICT
DELETE FROM tipo WHERE nombre_tipo = 'Agua';

-- Procedimiento con transacción: tipo que no existe. Después se revisa que no
-- haya quedado nada guardado a medias (el conteo debe dar 0).
CALL sp_registrar_pokemon(1026, 'Prueba', 'Cósmico', NULL, 'Ambos', 1.0, 10.0, NULL);
SELECT COUNT(*) AS debe_ser_cero FROM pokemon WHERE numero_nacional = 1026;


-- Pruebas de las restricciones que se agregaron para el documento final

-- Género que no está en el catálogo. Error: foreign key constraint fails
UPDATE pokemon SET id_genero = 99 WHERE numero_nacional = 25;

-- Peso negativo. Error: Check constraint 'ck_pokemon_peso' is violated
UPDATE pokemon SET peso_kg = -5 WHERE numero_nacional = 25;

-- Precisión mayor a 100. Error: Check constraint 'ck_ataque_precision' is violated
UPDATE ataque SET precision_ataque = 150 WHERE nombre_ataque = 'Trueno';

-- Categoría repetida. Error: Duplicate entry (uq_categoria_nombre)
INSERT INTO categoria_ataque (nombre_categoria) VALUES ('Físico');

-- Un Pokémon que evoluciona en sí mismo. Error: lo detiene el trigger T6
INSERT INTO evolucion (id_pokemon_base, id_pokemon_evolucion, id_metodo) VALUES (25, 25, 1);

-- Segunda preevolución para Raichu (#26). Error: Duplicate entry (uq_evolucion_destino)
INSERT INTO evolucion (id_pokemon_base, id_pokemon_evolucion, id_metodo) VALUES (1, 26, 1);

-- La misma habilidad dos veces al mismo Pokémon. Error: Duplicate entry (PRIMARY)
INSERT INTO pokemon_habilidad (id_pokemon, id_habilidad)
SELECT id_pokemon, id_habilidad FROM pokemon_habilidad WHERE id_pokemon = 25 LIMIT 1;

-- Borrar una región que tiene Pokédex y Pokémon. Error: lo impide el RESTRICT
DELETE FROM region WHERE nombre_region = 'Kanto';

-- Borrar un género que se está usando. Error: lo impide el RESTRICT
DELETE FROM genero WHERE nombre_genero = 'Ambos';

-- El mismo tipo como principal y secundario. Error: 'Los dos tipos deben ser distintos.'
CALL sp_registrar_pokemon(1027, 'Prueba', 'Fuego', 'Fuego', 'Ambos', 1.0, 10.0, NULL);
SELECT COUNT(*) AS debe_ser_cero FROM pokemon WHERE numero_nacional = 1027;
