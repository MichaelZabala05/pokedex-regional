-- Proyecto final Bases de Datos I - Pokédex Regional
-- Michael Sebastian Zabala - 1000337313
-- Usuario de la aplicación (plantilla)
--
-- Pasos:
--   1. Copiar este archivo como usuario_app.sql
--   2. Cambiar CAMBIE_ESTA_CLAVE por una contraseña propia, la misma que se
--      pone en backend/.env (DB_PASSWORD).
--   3. Ejecutarlo como root después de 02_logica.sql.
-- usuario_app.sql está en el .gitignore para que la contraseña no quede
-- en el repositorio.
--
-- La API no se conecta con root. El usuario pokedex_app solo tiene SELECT
-- (leer) y EXECUTE (ejecutar procedimientos). Para insertar, editar o
-- borrar tiene que usar los procedimientos, que validan los datos antes;
-- no puede hacer un INSERT o DELETE directo sobre las tablas.
CREATE USER IF NOT EXISTS 'pokedex_app'@'localhost' IDENTIFIED BY 'CAMBIE_ESTA_CLAVE';
CREATE USER IF NOT EXISTS 'pokedex_app'@'127.0.0.1' IDENTIFIED BY 'CAMBIE_ESTA_CLAVE';
GRANT SELECT, EXECUTE ON pokedex_nacional.* TO 'pokedex_app'@'localhost';
GRANT SELECT, EXECUTE ON pokedex_nacional.* TO 'pokedex_app'@'127.0.0.1';
FLUSH PRIVILEGES;

-- Revisar que solo tenga SELECT y EXECUTE
SHOW GRANTS FOR 'pokedex_app'@'localhost';
