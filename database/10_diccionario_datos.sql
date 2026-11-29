-- Proyecto final Bases de Datos I - Pokédex Regional
-- Michael Sebastian Zabala - 1000337313
-- Script 10: diccionario de datos
--
-- En el script 01 cada tabla y cada columna quedó con un COMMENT que dice
-- qué guarda. Con estas dos consultas el diccionario de datos se saca
-- directamente de la base, y así coincide con lo que está en el informe.
USE pokedex_nacional;
SET NAMES utf8mb4;

-- 1. Tablas con su descripción y cantidad de filas (table_rows es aproximado)
SELECT t.table_name    AS tabla,
       t.table_comment AS para_que_sirve,
       t.table_rows    AS filas_aprox
  FROM information_schema.tables t
 WHERE t.table_schema = 'pokedex_nacional' AND t.table_type = 'BASE TABLE'
 ORDER BY t.table_name;

-- 2. Diccionario completo: una fila por cada columna de cada tabla
SELECT c.table_name  AS tabla,
       c.column_name AS columna,
       c.column_type AS tipo_dato,
       IF(c.is_nullable = 'YES', 'Sí', 'No') AS nulo,
       TRIM(BOTH ',' FROM CONCAT_WS(',',
         IF(c.column_key = 'PRI', 'PK', NULL),
         IF(EXISTS (SELECT 1 FROM information_schema.key_column_usage k
                     WHERE k.table_schema = c.table_schema AND k.table_name = c.table_name
                       AND k.column_name = c.column_name AND k.referenced_table_name IS NOT NULL), 'FK', NULL),
         IF(c.column_key = 'UNI', 'UK', NULL))) AS clave,
       c.column_default AS valor_por_defecto,
       c.column_comment AS descripcion
  FROM information_schema.columns c
  JOIN information_schema.tables t
    ON t.table_schema = c.table_schema AND t.table_name = c.table_name
 WHERE c.table_schema = 'pokedex_nacional' AND t.table_type = 'BASE TABLE'
 ORDER BY c.table_name, c.ordinal_position;
