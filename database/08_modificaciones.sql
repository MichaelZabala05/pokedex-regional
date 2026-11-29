-- Proyecto final Bases de Datos I - Pokédex Regional
-- Michael Sebastian Zabala - 1000337313
-- Script 08: modificaciones, ALTER y alertas antes de borrar (sección 8)
--
-- Se ejecuta una sola vez, después de los scripts 01 a 04, con root.
-- Igual que en los talleres, antes y después de cada cambio hay un SELECT
-- para ver qué cambió y tomar la captura.
USE pokedex_nacional;
SET NAMES utf8mb4;

-- ---------------------------------------------------------------------
-- 8.1 MODIFICACIÓN Y ELIMINACIÓN DE DATOS (3 UPDATE y 2 DELETE)
-- Todos llevan WHERE para cambiar solo las filas que se quieren.
-- ---------------------------------------------------------------------

-- UPDATE 1: completar un dato que faltaba.
-- Wyrdeer (#899) quedó sin descripción porque la fuente no la trae en español.
SELECT numero_nacional, descripcion FROM pokemon WHERE numero_nacional = 899;   -- antes

UPDATE pokemon
   SET descripcion = 'Evolución de Stantler propia de Hisui. Usa sus astas para crear barreras psíquicas.'
 WHERE numero_nacional = 899;

SELECT numero_nacional, descripcion FROM pokemon WHERE numero_nacional = 899;   -- después

-- UPDATE 2: cambiar el poder de un ataque.
-- En la sexta generación Lanzallamas bajó de 95 a 90. Aquí se le devuelve
-- el 95 para mostrar un cambio de un dato numérico.
SELECT nombre_ataque, poder, precision_ataque FROM ataque WHERE nombre_ataque = 'Lanzallamas';   -- antes

UPDATE ataque
   SET poder = 95
 WHERE nombre_ataque = 'Lanzallamas';

SELECT nombre_ataque, poder, precision_ataque FROM ataque WHERE nombre_ataque = 'Lanzallamas';   -- después

-- UPDATE 3: UPDATE con JOIN entre dos tablas.
-- La variante Shiny de Pecharunt (#1025) no se puede conseguir en los
-- juegos, entonces se marca como no disponible. Se necesita el JOIN porque
-- el número nacional está en pokemon y la disponibilidad en variante_color.
SELECT p.numero_nacional, v.tipo_color, v.disponible
  FROM variante_color v JOIN pokemon p ON p.id_pokemon = v.id_pokemon
 WHERE p.numero_nacional = 1025;                                                -- antes

UPDATE variante_color v
  JOIN pokemon p ON p.id_pokemon = v.id_pokemon
   SET v.disponible = FALSE
 WHERE p.numero_nacional = 1025
   AND v.tipo_color = 'Shiny';

SELECT p.numero_nacional, v.tipo_color, v.disponible
  FROM variante_color v JOIN pokemon p ON p.id_pokemon = v.id_pokemon
 WHERE p.numero_nacional = 1025;                                                -- después

-- DELETE 1: borrar un Pokémon de prueba.
-- Para no borrar un Pokémon real, primero se crea uno de prueba con el
-- procedimiento y después se borra. Al borrarlo, el trigger guarda la
-- auditoría y el ON DELETE CASCADE borra sus nombres, tipos y variantes.
CALL sp_registrar_pokemon(1026, 'Pokémon de prueba',
                          'Normal', NULL, 'Ambos', 1.0, 10.0, 'Registro temporal para la demostración');

SELECT p.numero_nacional,
       (SELECT COUNT(*) FROM nombre_pokemon n WHERE n.id_pokemon = p.id_pokemon) AS nombres,
       (SELECT COUNT(*) FROM variante_color v WHERE v.id_pokemon = p.id_pokemon) AS variantes
  FROM pokemon p WHERE p.numero_nacional = 1026;                                -- antes

DELETE FROM pokemon WHERE numero_nacional = 1026;

SELECT COUNT(*) AS pokemon_1026 FROM pokemon WHERE numero_nacional = 1026;     -- después: 0
SELECT COUNT(*) AS nombres_huerfanos
  FROM nombre_pokemon n LEFT JOIN pokemon p ON p.id_pokemon = n.id_pokemon
 WHERE p.id_pokemon IS NULL;                                                    -- 0: el CASCADE no dejó nombres sueltos

-- DELETE 2: quitarle a Pikachu (#25) su habilidad oculta.
-- Solo se borra la fila de la tabla intermedia pokemon_habilidad. La
-- habilidad sigue en el catálogo porque otros Pokémon la tienen.
SELECT h.nombre_habilidad, ph.es_oculta
  FROM pokemon_habilidad ph
  JOIN habilidad h ON h.id_habilidad = ph.id_habilidad
  JOIN pokemon p   ON p.id_pokemon   = ph.id_pokemon
 WHERE p.numero_nacional = 25;                                                  -- antes

DELETE ph FROM pokemon_habilidad ph
  JOIN pokemon p ON p.id_pokemon = ph.id_pokemon
 WHERE p.numero_nacional = 25
   AND ph.es_oculta = TRUE;

SELECT h.nombre_habilidad, ph.es_oculta
  FROM pokemon_habilidad ph
  JOIN habilidad h ON h.id_habilidad = ph.id_habilidad
  JOIN pokemon p   ON p.id_pokemon   = ph.id_pokemon
 WHERE p.numero_nacional = 25;                                                  -- después: ya no sale la oculta

-- Transacción con ROLLBACK: un cambio que se deshace.
-- Se duplica el peso de Snorlax (#143) dentro de la transacción y luego se
-- hace ROLLBACK, para mostrar que nada queda guardado hasta el COMMIT.
SELECT numero_nacional, peso_kg FROM pokemon WHERE numero_nacional = 143;       -- antes: 460.0

START TRANSACTION;
  UPDATE pokemon SET peso_kg = peso_kg * 2 WHERE numero_nacional = 143;
  SELECT numero_nacional, peso_kg FROM pokemon WHERE numero_nacional = 143;     -- dentro de la transacción: 920.0
ROLLBACK;

SELECT numero_nacional, peso_kg FROM pokemon WHERE numero_nacional = 143;       -- después: 460.0 otra vez

-- ---------------------------------------------------------------------
-- 8.2 CAMBIOS DE ESTRUCTURA (3 ALTER TABLE)
-- ---------------------------------------------------------------------

-- ALTER 1: agregar una columna.
-- A los ataques les faltaban los PP (cuántas veces se puede usar el ataque).
-- Se deja NULL porque para la mayoría todavía no se tiene el dato; luego se
-- llenan algunos con UPDATE.
DESCRIBE ataque;                                                                -- antes

ALTER TABLE ataque
  ADD COLUMN pp TINYINT UNSIGNED NULL
      COMMENT 'Puntos de poder: veces que se puede usar el ataque. NULL si aún no se tiene el dato.'
      AFTER precision_ataque;

UPDATE ataque SET pp = 15 WHERE nombre_ataque IN ('Lanzallamas', 'Surf');
UPDATE ataque SET pp = 5  WHERE nombre_ataque = 'Hidrobomba';
UPDATE ataque SET pp = 10 WHERE nombre_ataque = 'Trueno';

DESCRIBE ataque;                                                                -- después
SELECT nombre_ataque, poder, precision_ataque, pp
  FROM ataque WHERE nombre_ataque IN ('Lanzallamas', 'Hidrobomba', 'Surf', 'Trueno');

-- ALTER 2: agregar una restricción. Los PP de un ataque van de 1 a 64.
ALTER TABLE ataque
  ADD CONSTRAINT ck_ataque_pp CHECK (pp BETWEEN 1 AND 64);

SELECT constraint_name, check_clause
  FROM information_schema.check_constraints
 WHERE constraint_schema = 'pokedex_nacional' AND constraint_name = 'ck_ataque_pp';
-- Para probarla (debe fallar): UPDATE ataque SET pp = 99 WHERE nombre_ataque = 'Surf';

-- ALTER 3: cambiar el tamaño de una columna.
-- Algunas descripciones de la Pokédex en otros idiomas pasan de 500
-- caracteres, entonces se amplía la columna a 600.
SELECT column_name, column_type FROM information_schema.columns
 WHERE table_schema = 'pokedex_nacional' AND table_name = 'pokemon'
   AND column_name = 'descripcion';                                             -- antes: varchar(500)

-- MODIFY vuelve a definir toda la columna. Si no se repite el COMMENT se
-- borra, por eso se escribe otra vez.
ALTER TABLE pokemon
  MODIFY COLUMN descripcion VARCHAR(600) NULL
      COMMENT 'Texto de la Pokédex en español (versión más reciente). NULL si la fuente no lo trae.';

SELECT column_name, column_type FROM information_schema.columns
 WHERE table_schema = 'pokedex_nacional' AND table_name = 'pokemon'
   AND column_name = 'descripcion';                                             -- después: varchar(600)

-- ---------------------------------------------------------------------
-- 8.3 ALERTAS ANTES DE BORRAR
-- (la confirmación en pantalla antes de borrar la hace la aplicación)
-- ---------------------------------------------------------------------

-- Auditoría de borrado: la llenan los triggers T1 y T2 de 02_logica.sql.
-- Aquí debe aparecer el Pokémon de prueba que se borró en el DELETE 1.
SELECT id_auditoria, tabla_afectada, id_registro, detalle, usuario, fecha_borrado
  FROM auditoria_borrado
 ORDER BY fecha_borrado DESC;

-- Borrar datos que tienen dependencias.
-- Antes de borrar algo se revisa qué tablas dependen de él. Ejemplo con region:
SELECT table_name AS tabla_hija, constraint_name, delete_rule
  FROM information_schema.referential_constraints
 WHERE constraint_schema = 'pokedex_nacional'
   AND referenced_table_name = 'region';

-- Si se intenta borrar una región que tiene Pokémon, el RESTRICT no lo deja.
-- Para ver el error se puede ejecutar a mano:
--   DELETE FROM region WHERE nombre_region = 'Kanto';
--   ERROR 1451: Cannot delete or update a parent row: a foreign key constraint fails
-- En cambio, al borrar un Pokémon el CASCADE sí borra sus nombres, tipos,
-- ataques, habilidades, variantes, imágenes y evoluciones (como en el DELETE 1).

-- Pasos antes de hacer un DROP TABLE:
--   1. Revisar qué tablas dependen de ella (la consulta de arriba).
--   2. Sacar un respaldo de la tabla.
--   3. Revisar que el respaldo tenga las mismas filas.
--   4. Hacer el DROP. Si otra tabla la referencia, MySQL no deja:
--      ERROR 3730 Cannot drop table referenced by a foreign key constraint.
-- Ejemplo con la tabla de auditoría, que no tiene tablas hijas:
DROP TABLE IF EXISTS respaldo_auditoria_borrado;
CREATE TABLE respaldo_auditoria_borrado AS SELECT * FROM auditoria_borrado;     -- paso 2: respaldo

SELECT (SELECT COUNT(*) FROM auditoria_borrado)          AS filas_originales,
       (SELECT COUNT(*) FROM respaldo_auditoria_borrado) AS filas_respaldo;      -- paso 3: revisar

-- Paso 4: el DROP no se ejecuta aquí para no perder la auditoría.
-- Para ver cómo MySQL bloquea el DROP de una tabla referenciada:
--   DROP TABLE region;
--   ERROR 3730: Cannot drop table 'region' referenced by a foreign key constraint
