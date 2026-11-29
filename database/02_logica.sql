-- Proyecto final Bases de Datos I - Pokédex Regional
-- Michael Sebastian Zabala - 1000337313
-- Script 02: triggers, vistas, función y procedimientos almacenados
--
-- Este script se corre después del 01 y antes del 03 (datos). El orden
-- importa porque el trigger que crea las variantes Normal y Shiny tiene
-- que existir cuando se insertan los Pokémon; si no, quedan sin variantes.
--
-- La idea fue que las reglas importantes las haga cumplir la base de datos
-- y no solo la aplicación. Así, aunque alguien inserte datos directo en
-- Workbench, las reglas se siguen cumpliendo.
USE pokedex_nacional;
SET NAMES utf8mb4;


-- ---------------------------------------------------------------------
-- 1. TRIGGERS
-- ---------------------------------------------------------------------
DELIMITER $$

-- T1. Auditoría cuando se borra un Pokémon.
-- Se hizo BEFORE DELETE y no AFTER porque antes de borrar todavía existe
-- el nombre del Pokémon; después el ON DELETE CASCADE ya lo borró y no se
-- podría guardar en el detalle.
-- USER() guarda el usuario que hizo el borrado (por ejemplo
-- pokedex_app@localhost) y la fecha la pone el DEFAULT de la tabla.
DROP TRIGGER IF EXISTS trg_pokemon_bd_auditoria $$
CREATE TRIGGER trg_pokemon_bd_auditoria
BEFORE DELETE ON pokemon
FOR EACH ROW
BEGIN
  DECLARE v_nombre VARCHAR(40);

  SELECT n.nombre INTO v_nombre
    FROM nombre_pokemon n
    JOIN idioma i ON i.id_idioma = n.id_idioma
   WHERE n.id_pokemon = OLD.id_pokemon AND i.codigo_idioma = 'es-419';

  INSERT INTO auditoria_borrado (tabla_afectada, id_registro, detalle, usuario)
  VALUES ('pokemon', OLD.id_pokemon,
          CONCAT('Pokémon #', LPAD(OLD.numero_nacional, 4, '0'), ' ',
                 COALESCE(v_nombre, '(sin nombre)'),
                 ' con sus nombres, tipos, ataques, habilidades, variantes y evoluciones'),
          USER());
END $$

-- T2. Auditoría cuando se borra un ataque (mismo funcionamiento que T1).
DROP TRIGGER IF EXISTS trg_ataque_bd_auditoria $$
CREATE TRIGGER trg_ataque_bd_auditoria
BEFORE DELETE ON ataque
FOR EACH ROW
BEGIN
  INSERT INTO auditoria_borrado (tabla_afectada, id_registro, detalle, usuario)
  VALUES ('ataque', OLD.id_ataque, CONCAT('Ataque ', OLD.nombre_ataque), USER());
END $$

-- T3. El número nacional no se puede cambiar.
-- Esto no se puede hacer con un CHECK porque el CHECK solo ve el valor
-- nuevo. Con el trigger se compara el valor nuevo (NEW) con el viejo (OLD).
DROP TRIGGER IF EXISTS trg_pokemon_bu_numero_inmutable $$
CREATE TRIGGER trg_pokemon_bu_numero_inmutable
BEFORE UPDATE ON pokemon
FOR EACH ROW
BEGIN
  IF NEW.numero_nacional <> OLD.numero_nacional THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'El numero nacional de un Pokemon no se puede modificar.';
  END IF;
END $$

-- T4. Cada vez que se inserta un Pokémon se le crean sus dos variantes,
-- Normal y Shiny. Así no hay que acordarse de insertarlas a mano.
DROP TRIGGER IF EXISTS trg_pokemon_ai_variantes $$
CREATE TRIGGER trg_pokemon_ai_variantes
AFTER INSERT ON pokemon
FOR EACH ROW
BEGIN
  INSERT INTO variante_color (id_pokemon, tipo_color, disponible)
  VALUES (NEW.id_pokemon, 'Normal', TRUE),
         (NEW.id_pokemon, 'Shiny',  TRUE);
END $$

-- T5. No se puede poner un tipo secundario (posición 2) si el Pokémon
-- todavía no tiene tipo principal (posición 1).
DROP TRIGGER IF EXISTS trg_pokemon_tipo_bi_secundario $$
CREATE TRIGGER trg_pokemon_tipo_bi_secundario
BEFORE INSERT ON pokemon_tipo
FOR EACH ROW
BEGIN
  IF NEW.posicion_tipo = 2 AND NOT EXISTS (
       SELECT 1 FROM pokemon_tipo
        WHERE id_pokemon = NEW.id_pokemon AND posicion_tipo = 1) THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'Debe registrar primero el tipo principal (posicion 1).';
  END IF;
END $$

-- T6 y T7. Un Pokémon no puede evolucionar en sí mismo.
-- Van dos triggers, uno para INSERT y otro para UPDATE. Se hizo con
-- trigger porque MySQL no deja poner un CHECK en columnas con ON DELETE CASCADE.
DROP TRIGGER IF EXISTS trg_evolucion_bi_valida $$
CREATE TRIGGER trg_evolucion_bi_valida
BEFORE INSERT ON evolucion
FOR EACH ROW
BEGIN
  IF NEW.id_pokemon_base = NEW.id_pokemon_evolucion THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Un Pokemon no puede evolucionar en si mismo.';
  END IF;
END $$

DROP TRIGGER IF EXISTS trg_evolucion_bu_valida $$
CREATE TRIGGER trg_evolucion_bu_valida
BEFORE UPDATE ON evolucion
FOR EACH ROW
BEGIN
  IF NEW.id_pokemon_base = NEW.id_pokemon_evolucion THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Un Pokemon no puede evolucionar en si mismo.';
  END IF;
END $$

DELIMITER ;


-- ---------------------------------------------------------------------
-- 2. VISTAS
-- Como los datos quedaron repartidos en varias tablas por la
-- normalización, los JOIN que más se repiten se dejaron en vistas para no
-- escribirlos cada vez.
-- ---------------------------------------------------------------------

-- V1. Un Pokémon por fila con sus nombres, tipos, género, medidas e
-- imagen. Es la que usa el listado de la aplicación.
-- Los nombres están en filas (uno por idioma), entonces con MAX(CASE ...)
-- se pasan a columnas.
CREATE OR REPLACE VIEW vw_pokemon_resumen AS
SELECT p.id_pokemon,
       p.numero_nacional,
       MAX(CASE WHEN i.codigo_idioma = 'es-419'  THEN n.nombre END) AS nombre_latino,
       MAX(CASE WHEN i.codigo_idioma = 'ja'      THEN n.nombre END) AS nombre_japones,
       MAX(CASE WHEN i.codigo_idioma = 'ja-Latn' THEN n.nombre END) AS nombre_romaji,
       (SELECT t.nombre_tipo FROM pokemon_tipo pt JOIN tipo t ON t.id_tipo = pt.id_tipo
         WHERE pt.id_pokemon = p.id_pokemon AND pt.posicion_tipo = 1) AS tipo_principal,
       (SELECT t.nombre_tipo FROM pokemon_tipo pt JOIN tipo t ON t.id_tipo = pt.id_tipo
         WHERE pt.id_pokemon = p.id_pokemon AND pt.posicion_tipo = 2) AS tipo_secundario,
       g.nombre_genero,
       p.altura_m,
       p.peso_kg,
       (SELECT im.url_imagen FROM imagen im
          JOIN variante_color v ON v.id_variante = im.id_variante
         WHERE v.id_pokemon = p.id_pokemon AND v.tipo_color = 'Normal'
         ORDER BY im.id_imagen LIMIT 1) AS imagen_normal
  FROM pokemon p
  JOIN genero g              ON g.id_genero  = p.id_genero
  LEFT JOIN nombre_pokemon n ON n.id_pokemon = p.id_pokemon
  LEFT JOIN idioma i         ON i.id_idioma  = n.id_idioma
 GROUP BY p.id_pokemon, p.numero_nacional, g.nombre_genero, p.altura_m, p.peso_kg;

-- V2. Pokémon por región. Sale de las Pokédex regionales.
-- Lleva DISTINCT porque un Pokémon puede estar en dos Pokédex de la misma
-- región (por ejemplo Johto original y Johto de los remakes).
CREATE OR REPLACE VIEW vw_pokemon_region AS
SELECT DISTINCT ppr.id_pokemon, rg.id_region, rg.nombre_region
  FROM pokemon_pokedex_regional ppr
  JOIN pokedex_regional pd ON pd.id_pokedex_regional = ppr.id_pokedex_regional
  JOIN region rg           ON rg.id_region = pd.id_region;

-- V3. Ataques de cada Pokémon con su tipo, categoría, poder y precisión.
CREATE OR REPLACE VIEW vw_ataques_pokemon AS
SELECT pa.id_pokemon, a.id_ataque, a.nombre_ataque,
       t.nombre_tipo AS tipo_ataque, c.nombre_categoria AS categoria,
       a.poder, a.precision_ataque
  FROM pokemon_ataque pa
  JOIN ataque a           ON a.id_ataque    = pa.id_ataque
  JOIN tipo t             ON t.id_tipo      = a.id_tipo
  JOIN categoria_ataque c ON c.id_categoria = a.id_categoria;

-- V4. Nombres con su significado. Es LEFT JOIN porque no todos los
-- nombres tienen significado; con JOIN normal esos nombres no saldrían.
CREATE OR REPLACE VIEW vw_nombres_significado AS
SELECT p.id_pokemon, p.numero_nacional,
       i.codigo_idioma, i.nombre_idioma, n.nombre,
       s.significado, s.origen_etimologico
  FROM pokemon p
  JOIN nombre_pokemon n          ON n.id_pokemon = p.id_pokemon
  JOIN idioma i                  ON i.id_idioma  = n.id_idioma
  LEFT JOIN significado_nombre s ON s.id_nombre  = n.id_nombre;

-- V5. Pokémon por tipo, diciendo si es su tipo principal o secundario.
CREATE OR REPLACE VIEW vw_pokemon_por_tipo AS
SELECT t.id_tipo, t.nombre_tipo, pt.posicion_tipo,
       CASE pt.posicion_tipo WHEN 1 THEN 'Principal' ELSE 'Secundario' END AS rol_tipo,
       r.id_pokemon, r.numero_nacional, r.nombre_latino, r.nombre_japones, r.imagen_normal
  FROM tipo t
  JOIN pokemon_tipo pt      ON pt.id_tipo = t.id_tipo
  JOIN vw_pokemon_resumen r ON r.id_pokemon = pt.id_pokemon;

-- V6. Pokémon por Pokédex regional, con el número regional y el nacional.
CREATE OR REPLACE VIEW vw_pokemon_por_region AS
SELECT rg.id_region, rg.nombre_region,
       pd.id_pokedex_regional, pd.nombre_pokedex,
       ppr.numero_regional,
       r.id_pokemon, r.numero_nacional, r.nombre_latino, r.tipo_principal, r.tipo_secundario,
       r.imagen_normal
  FROM region rg
  JOIN pokedex_regional pd          ON pd.id_region = rg.id_region
  JOIN pokemon_pokedex_regional ppr ON ppr.id_pokedex_regional = pd.id_pokedex_regional
  JOIN vw_pokemon_resumen r         ON r.id_pokemon = ppr.id_pokemon;

-- V7. Pokémon por subregión, con la región a la que pertenece.
CREATE OR REPLACE VIEW vw_pokemon_por_subregion AS
SELECT s.id_subregion, s.nombre_subregion,
       rg.id_region, rg.nombre_region AS region_principal,
       r.id_pokemon, r.numero_nacional, r.nombre_latino, r.tipo_principal, r.tipo_secundario,
       r.imagen_normal
  FROM subregion s
  JOIN region rg            ON rg.id_region = s.id_region
  JOIN pokemon_subregion ps ON ps.id_subregion = s.id_subregion
  JOIN vw_pokemon_resumen r ON r.id_pokemon = ps.id_pokemon;


-- ---------------------------------------------------------------------
-- 3. FUNCIÓN Y PROCEDIMIENTOS ALMACENADOS
-- ---------------------------------------------------------------------
DELIMITER $$

-- F1. Devuelve cuántos ataques puede aprender un Pokémon.
-- Se usa en la consulta 6 (Pokémon con más ataques que el promedio).
-- READS SQL DATA se pone porque MySQL lo pide cuando una función lee tablas.
DROP FUNCTION IF EXISTS fn_cantidad_ataques $$
CREATE FUNCTION fn_cantidad_ataques(p_id_pokemon INT UNSIGNED)
RETURNS INT
READS SQL DATA
BEGIN
  RETURN (SELECT COUNT(*) FROM pokemon_ataque WHERE id_pokemon = p_id_pokemon);
END $$

-- P1. Buscar un Pokémon. Si el texto es un número (con o sin #) busca
-- exacto por número nacional; si no, busca por parte del nombre en
-- español, japonés o romaji.
DROP PROCEDURE IF EXISTS sp_buscar_pokemon $$
CREATE PROCEDURE sp_buscar_pokemon(IN p_texto VARCHAR(40))
BEGIN
  DECLARE v_texto VARCHAR(40) DEFAULT TRIM(LEADING '#' FROM TRIM(p_texto));

  IF v_texto REGEXP '^[0-9]+$' THEN
    SELECT * FROM vw_pokemon_resumen
     WHERE numero_nacional = CAST(v_texto AS UNSIGNED);
  ELSE
    SELECT DISTINCT r.*
      FROM vw_pokemon_resumen r
      JOIN nombre_pokemon n ON n.id_pokemon = r.id_pokemon
      JOIN idioma i         ON i.id_idioma  = n.id_idioma
     WHERE i.codigo_idioma IN ('es-419', 'ja', 'ja-Latn')
       AND n.nombre LIKE CONCAT('%', v_texto, '%')
     ORDER BY r.numero_nacional
     LIMIT 50;
  END IF;
END $$

-- P2. Registrar un Pokémon nuevo.
-- Tiene que insertar en tres tablas (pokemon, nombre_pokemon y
-- pokemon_tipo), por eso se hizo con transacción. Si algo falla (número
-- repetido, tipo que no existe, altura negativa, etc.) el EXIT HANDLER
-- hace ROLLBACK y no queda un Pokémon a medias, por ejemplo sin nombre.
-- Antes de empezar se revisa que los tipos y el género existan para dar un
-- mensaje de error claro.
DROP PROCEDURE IF EXISTS sp_registrar_pokemon $$
CREATE PROCEDURE sp_registrar_pokemon(
  IN p_numero_nacional SMALLINT UNSIGNED,
  IN p_nombre_latino   VARCHAR(40),
  IN p_tipo_principal  VARCHAR(20),
  IN p_tipo_secundario VARCHAR(20),
  IN p_genero          VARCHAR(20),
  IN p_altura_m        DECIMAL(4,1),
  IN p_peso_kg         DECIMAL(5,1),
  IN p_descripcion     VARCHAR(500))
BEGIN
  DECLARE v_id INT UNSIGNED;
  DECLARE v_t1 TINYINT UNSIGNED;
  DECLARE v_t2 TINYINT UNSIGNED;
  DECLARE v_genero TINYINT UNSIGNED;

  DECLARE EXIT HANDLER FOR SQLEXCEPTION
  BEGIN
    ROLLBACK;
    RESIGNAL;            -- devuelve el mismo error a quien llamó el procedimiento
  END;

  SELECT id_tipo INTO v_t1 FROM tipo WHERE nombre_tipo = p_tipo_principal;
  IF v_t1 IS NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El tipo principal no existe.';
  END IF;
  IF p_tipo_secundario IS NOT NULL AND p_tipo_secundario <> '' THEN
    SELECT id_tipo INTO v_t2 FROM tipo WHERE nombre_tipo = p_tipo_secundario;
    IF v_t2 IS NULL THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El tipo secundario no existe.';
    END IF;
    IF v_t2 = v_t1 THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Los dos tipos deben ser distintos.';
    END IF;
  END IF;
  SELECT id_genero INTO v_genero FROM genero WHERE nombre_genero = p_genero;
  IF v_genero IS NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El genero no existe.';
  END IF;

  START TRANSACTION;
    INSERT INTO pokemon (numero_nacional, id_genero, altura_m, peso_kg, descripcion)
    VALUES (p_numero_nacional, v_genero, p_altura_m, p_peso_kg, NULLIF(p_descripcion, ''));
    SET v_id = LAST_INSERT_ID();                  -- en este punto el trigger T4 ya creó las variantes

    -- Solo se pide el nombre en español. Los nombres en japonés y romaji
    -- de los 1025 Pokémon vienen en 03_datos.sql; no tenía sentido pedirle
    -- al usuario que escriba el nombre en japonés al registrar uno nuevo.
    INSERT INTO nombre_pokemon (id_pokemon, id_idioma, nombre)
    SELECT v_id, id_idioma, p_nombre_latino FROM idioma WHERE codigo_idioma = 'es-419';

    INSERT INTO pokemon_tipo (id_pokemon, id_tipo, posicion_tipo) VALUES (v_id, v_t1, 1);
    IF v_t2 IS NOT NULL THEN
      INSERT INTO pokemon_tipo (id_pokemon, id_tipo, posicion_tipo) VALUES (v_id, v_t2, 2);
    END IF;
  COMMIT;

  SELECT v_id AS id_pokemon;
END $$

-- P3. Editar un Pokémon (también con transacción).
-- El número nacional no se edita, se usa para encontrar el Pokémon.
-- El nombre se actualiza con INSERT ... ON DUPLICATE KEY UPDATE en vez de
-- borrarlo e insertarlo otra vez, para que conserve su id_nombre y no se
-- pierda el significado que tiene asociado.
DROP PROCEDURE IF EXISTS sp_actualizar_pokemon $$
CREATE PROCEDURE sp_actualizar_pokemon(
  IN p_numero_nacional SMALLINT UNSIGNED,
  IN p_nombre_latino   VARCHAR(40),
  IN p_tipo_principal  VARCHAR(20),
  IN p_tipo_secundario VARCHAR(20),
  IN p_genero          VARCHAR(20),
  IN p_altura_m        DECIMAL(4,1),
  IN p_peso_kg         DECIMAL(5,1),
  IN p_descripcion     VARCHAR(500))
BEGIN
  DECLARE v_id INT UNSIGNED;
  DECLARE v_t1 TINYINT UNSIGNED;
  DECLARE v_t2 TINYINT UNSIGNED;
  DECLARE v_genero TINYINT UNSIGNED;

  DECLARE EXIT HANDLER FOR SQLEXCEPTION
  BEGIN
    ROLLBACK;
    RESIGNAL;
  END;

  SELECT id_pokemon INTO v_id FROM pokemon WHERE numero_nacional = p_numero_nacional;
  IF v_id IS NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'No existe un Pokemon con ese numero nacional.';
  END IF;
  SELECT id_tipo INTO v_t1 FROM tipo WHERE nombre_tipo = p_tipo_principal;
  IF v_t1 IS NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El tipo principal no existe.';
  END IF;
  IF p_tipo_secundario IS NOT NULL AND p_tipo_secundario <> '' THEN
    SELECT id_tipo INTO v_t2 FROM tipo WHERE nombre_tipo = p_tipo_secundario;
    IF v_t2 IS NULL THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El tipo secundario no existe.';
    END IF;
    IF v_t2 = v_t1 THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Los dos tipos deben ser distintos.';
    END IF;
  END IF;
  SELECT id_genero INTO v_genero FROM genero WHERE nombre_genero = p_genero;
  IF v_genero IS NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El genero no existe.';
  END IF;

  START TRANSACTION;
    UPDATE pokemon
       SET id_genero = v_genero, altura_m = p_altura_m, peso_kg = p_peso_kg,
           descripcion = NULLIF(p_descripcion, '')
     WHERE id_pokemon = v_id;

    -- Solo se cambia el nombre en español; los otros idiomas quedan igual.
    INSERT INTO nombre_pokemon (id_pokemon, id_idioma, nombre)
    SELECT v_id, id_idioma, p_nombre_latino FROM idioma WHERE codigo_idioma = 'es-419'
    ON DUPLICATE KEY UPDATE nombre = VALUES(nombre);

    -- Los tipos se borran y se vuelven a insertar, primero el 1 y después
    -- el 2, porque el trigger T5 no deja insertar el 2 sin el 1.
    DELETE FROM pokemon_tipo WHERE id_pokemon = v_id;
    INSERT INTO pokemon_tipo (id_pokemon, id_tipo, posicion_tipo) VALUES (v_id, v_t1, 1);
    IF v_t2 IS NOT NULL THEN
      INSERT INTO pokemon_tipo (id_pokemon, id_tipo, posicion_tipo) VALUES (v_id, v_t2, 2);
    END IF;
  COMMIT;

  SELECT v_id AS id_pokemon;
END $$

-- P4. Eliminar un Pokémon.
-- Solo hace falta borrar de pokemon: el ON DELETE CASCADE borra sus
-- nombres, tipos, ataques, etc., y el trigger T1 deja el registro en la
-- auditoría. Al final devuelve el texto de lo que se borró para mostrarlo
-- en la aplicación.
DROP PROCEDURE IF EXISTS sp_eliminar_pokemon $$
CREATE PROCEDURE sp_eliminar_pokemon(IN p_numero_nacional SMALLINT UNSIGNED)
BEGIN
  DECLARE v_id INT UNSIGNED;

  DECLARE EXIT HANDLER FOR SQLEXCEPTION
  BEGIN
    ROLLBACK;
    RESIGNAL;
  END;

  SELECT id_pokemon INTO v_id FROM pokemon WHERE numero_nacional = p_numero_nacional;
  IF v_id IS NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'No existe un Pokemon con ese numero nacional.';
  END IF;

  START TRANSACTION;
    DELETE FROM pokemon WHERE id_pokemon = v_id;
  COMMIT;

  SELECT detalle FROM auditoria_borrado
   WHERE tabla_afectada = 'pokemon' AND id_registro = v_id
   ORDER BY id_auditoria DESC LIMIT 1;
END $$

-- P5. Registrar el significado de un nombre. Si ya tenía uno, lo
-- actualiza (ON DUPLICATE KEY UPDATE), así se respeta la relación 1 a 1.
DROP PROCEDURE IF EXISTS sp_registrar_significado $$
CREATE PROCEDURE sp_registrar_significado(
  IN p_numero_nacional SMALLINT UNSIGNED,
  IN p_codigo_idioma   VARCHAR(10),
  IN p_significado     VARCHAR(255),
  IN p_origen          VARCHAR(255))
BEGIN
  DECLARE v_id_nombre INT UNSIGNED;

  SELECT n.id_nombre INTO v_id_nombre
    FROM nombre_pokemon n
    JOIN pokemon p ON p.id_pokemon = n.id_pokemon
    JOIN idioma  i ON i.id_idioma  = n.id_idioma
   WHERE p.numero_nacional = p_numero_nacional
     AND i.codigo_idioma   = p_codigo_idioma;

  IF v_id_nombre IS NULL THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'No existe un nombre para ese Pokemon en ese idioma.';
  END IF;

  INSERT INTO significado_nombre (id_nombre, significado, origen_etimologico)
  VALUES (v_id_nombre, p_significado, p_origen)
  ON DUPLICATE KEY UPDATE significado = VALUES(significado),
                          origen_etimologico = VALUES(origen_etimologico);
END $$

DELIMITER ;


-- El usuario de la aplicación (pokedex_app) se crea en otro script,
-- usuario_app.sql, porque lleva la contraseña y no se sube al repositorio.
-- La plantilla es usuario_app.example.sql.

