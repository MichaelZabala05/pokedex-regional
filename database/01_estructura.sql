-- Proyecto final Bases de Datos I - Pokédex Regional
-- Universidad El Bosque
-- Michael Sebastian Zabala - 1000337313
-- Script 01: creación de la base de datos y de las tablas
-- Motor: MySQL 8.0.31 o superior (se necesita para CHECK, WITH RECURSIVE,
-- RANK() e INTERSECT, que se usan en los otros scripts).
--
-- Orden: primero se crean los catálogos (tablas que no tienen llaves
-- foráneas) y después las tablas que dependen de ellos. Si se crea una
-- tabla con una FK hacia una tabla que todavía no existe, MySQL da error,
-- por eso el orden importa.
--
-- Convenciones que se usaron en todo el proyecto:
--   - Nombres en minúscula y con guion bajo (snake_case).
--   - Cada entidad tiene su llave id_<tabla> con AUTO_INCREMENT.
--   - Las tablas intermedias (N:M) usan llave primaria compuesta.
--   - Las restricciones tienen nombre: pk_, fk_, uq_, ck_ e ix_, para
--     que cuando MySQL muestre un error se sepa cuál regla falló.
--   - utf8mb4, porque los nombres japoneses están en katakana y con
--     utf8 normal no se guardan bien.
--
-- Qué pasa al borrar (ON DELETE):
--   - CASCADE en lo que no tiene sentido sin su Pokémon: nombres, tipos
--     asignados, ataques asignados, variantes, imágenes, habilidades,
--     evoluciones y números regionales.
--   - RESTRICT en los catálogos (tipo, idioma, género, ataque, categoría,
--     habilidad, región y método): no se deja borrar un valor que se
--     está usando.
--   - ON UPDATE CASCADE en todas: si cambiara una llave, las FK se
--     actualizan solas (no debería pasar porque son AUTO_INCREMENT).

DROP DATABASE IF EXISTS pokedex_nacional;
CREATE DATABASE pokedex_nacional
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_0900_ai_ci;   -- ai_ci: busca sin importar tildes ni mayúsculas
USE pokedex_nacional;
SET NAMES utf8mb4;


-- ---------------------------------------------------------------------
-- 1. CATÁLOGOS
-- ---------------------------------------------------------------------

-- Género: Macho, Hembra, Ambos o Sin género.
-- Se hizo catálogo y no un texto dentro de pokemon para que solo existan
-- estos 4 valores. Si fuera texto libre podrían quedar "macho", "Macho "
-- o "masculino" y las consultas por género darían resultados distintos.
CREATE TABLE genero (
  id_genero     TINYINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT 'Identificador del género. Lo genera MySQL (AUTO_INCREMENT).',
  nombre_genero VARCHAR(20)      NOT NULL COMMENT 'Macho, Hembra, Ambos o Sin género. Único.',
  descripcion   VARCHAR(100)     NOT NULL COMMENT 'Explicación del género para mostrar en la aplicación.',
  CONSTRAINT pk_genero PRIMARY KEY (id_genero),
  CONSTRAINT uq_genero_nombre UNIQUE (nombre_genero)
) ENGINE = InnoDB
  COMMENT = 'Catálogo de los 4 géneros posibles de un Pokémon.';

-- Idioma: los idiomas en que se guarda el nombre de cada Pokémon.
-- La primera idea fue poner columnas nombre_es, nombre_ja, etc. en pokemon,
-- pero eso es un grupo repetitivo (no cumple 1FN) y para agregar un idioma
-- tocaría hacer ALTER TABLE. Con esta tabla agregar un idioma es un INSERT.
CREATE TABLE idioma (
  id_idioma     TINYINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT 'Identificador del idioma. Lo genera MySQL (AUTO_INCREMENT).',
  nombre_idioma VARCHAR(40)      NOT NULL COMMENT 'Nombre del idioma en español (p. ej. Japonés (romaji)). Único.',
  codigo_idioma VARCHAR(10)      NOT NULL COMMENT 'Código estándar BCP-47 (es-419, ja, ja-Latn, en). Único.',   -- es-419, ja, ja-Latn, en
  CONSTRAINT pk_idioma PRIMARY KEY (id_idioma),
  CONSTRAINT uq_idioma_nombre UNIQUE (nombre_idioma),
  CONSTRAINT uq_idioma_codigo UNIQUE (codigo_idioma)
) ENGINE = InnoDB
  COMMENT = 'Catálogo de idiomas en los que se guardan los nombres.';

-- Tipo: los 18 tipos (Fuego, Agua, Planta...).
-- El color de cada tipo no se guarda aquí porque es algo visual, eso lo
-- maneja la interfaz.
CREATE TABLE tipo (
  id_tipo     TINYINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT 'Identificador del tipo. Lo genera MySQL (AUTO_INCREMENT).',
  nombre_tipo VARCHAR(20)      NOT NULL COMMENT 'Nombre del tipo en español (Fuego, Agua…). Único.',
  CONSTRAINT pk_tipo PRIMARY KEY (id_tipo),
  CONSTRAINT uq_tipo_nombre UNIQUE (nombre_tipo)
) ENGINE = InnoDB
  COMMENT = 'Catálogo de los 18 tipos elementales.';

-- Categoría de ataque: Físico, Especial o Estado.
-- Es catálogo por la misma razón que género.
CREATE TABLE categoria_ataque (
  id_categoria     TINYINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT 'Identificador de la categoría. Lo genera MySQL (AUTO_INCREMENT).',
  nombre_categoria VARCHAR(10)      NOT NULL COMMENT 'Físico, Especial o Estado. Único.',
  CONSTRAINT pk_categoria_ataque PRIMARY KEY (id_categoria),
  CONSTRAINT uq_categoria_nombre UNIQUE (nombre_categoria)
) ENGINE = InnoDB
  COMMENT = 'Catálogo de categorías de ataque: Físico, Especial, Estado.';

-- Habilidad: Espesura, Mar Llamas, Torrente...
-- La descripción puede quedar NULL porque la fuente no la trae para todas.
CREATE TABLE habilidad (
  id_habilidad     SMALLINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT 'Identificador de la habilidad. Lo genera MySQL (AUTO_INCREMENT).',
  nombre_habilidad VARCHAR(40)       NOT NULL COMMENT 'Nombre en español de la habilidad. Único.',
  descripcion      VARCHAR(255)      NULL COMMENT 'Qué hace la habilidad (texto de la Pokédex). NULL si la fuente no lo trae.',
  CONSTRAINT pk_habilidad PRIMARY KEY (id_habilidad),
  CONSTRAINT uq_habilidad_nombre UNIQUE (nombre_habilidad)
) ENGINE = InnoDB
  COMMENT = 'Catálogo de habilidades que tienen los Pokémon cargados.';

-- Método de evolución: subir de nivel, usar objeto, intercambio...
CREATE TABLE metodo_evolucion (
  id_metodo     TINYINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT 'Identificador del método. Lo genera MySQL (AUTO_INCREMENT).',
  nombre_metodo VARCHAR(60)      NOT NULL COMMENT 'Cómo se evoluciona (Subir de nivel, Usar objeto…). Único.',
  CONSTRAINT pk_metodo_evolucion PRIMARY KEY (id_metodo),
  CONSTRAINT uq_metodo_nombre UNIQUE (nombre_metodo)
) ENGINE = InnoDB
  COMMENT = 'Catálogo de formas de evolucionar (subir de nivel, usar objeto, intercambio…).';

-- Región: Kanto, Johto, Hoenn, Sinnoh, Teselia, Kalos, Alola, Galar,
-- Hisui y Paldea (más Orre, que no tiene Pokédex; sirve para la consulta 8).
CREATE TABLE region (
  id_region     TINYINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT 'Identificador de la región. Lo genera MySQL (AUTO_INCREMENT).',
  nombre_region VARCHAR(30)      NOT NULL COMMENT 'Nombre oficial en español latino (Teselia = Unova). Único.',
  CONSTRAINT pk_region PRIMARY KEY (id_region),
  CONSTRAINT uq_region_nombre UNIQUE (nombre_region)
) ENGINE = InnoDB
  COMMENT = 'Catálogo de regiones del mundo Pokémon.';


-- ---------------------------------------------------------------------
-- 2. TABLA PRINCIPAL: POKEMON
-- ---------------------------------------------------------------------

-- Pokemon: los datos que son de cada especie (número, género, altura,
-- peso y descripción).
-- Decisiones:
--   - Se dejaron separados id_pokemon y numero_nacional. El número es un
--     dato del negocio; las FK de todo el modelo apuntan a id_pokemon y
--     así no dependen de él. El número se protege con UNIQUE y un trigger
--     no deja cambiarlo.
--   - El nombre no está en esta tabla. Está en nombre_pokemon (un nombre
--     por idioma). Si también estuviera aquí, el nombre en español
--     quedaría guardado dos veces.
--   - Altura y peso con DECIMAL y no FLOAT, para que los valores queden
--     exactos (FLOAT puede guardar 6.9 como 6.8999...).
CREATE TABLE pokemon (
  id_pokemon      INT UNSIGNED      NOT NULL AUTO_INCREMENT COMMENT 'Clave sustituta del Pokémon. Lo genera MySQL (AUTO_INCREMENT).',
  numero_nacional SMALLINT UNSIGNED NOT NULL COMMENT 'Número de la Pokédex Nacional (CHECK 1 a 9999; hoy 1 a 1025). Único; un trigger impide cambiarlo.',
  id_genero       TINYINT UNSIGNED  NOT NULL COMMENT 'Género posible del Pokémon (FK a genero).',
  altura_m        DECIMAL(4,1)      NOT NULL COMMENT 'Altura en metros (fuente en decímetros ÷ 10). CHECK > 0.',
  peso_kg         DECIMAL(5,1)      NOT NULL COMMENT 'Peso en kilogramos (fuente en hectogramos ÷ 10). CHECK > 0.',
  descripcion     VARCHAR(500)      NULL COMMENT 'Texto de la Pokédex en español (versión más reciente). NULL si la fuente no lo trae.',
  fecha_registro  DATETIME          NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT 'Fecha y hora de registro. DEFAULT CURRENT_TIMESTAMP.',
  CONSTRAINT pk_pokemon PRIMARY KEY (id_pokemon),
  CONSTRAINT uq_pokemon_numero UNIQUE (numero_nacional),
  CONSTRAINT ck_pokemon_numero CHECK (numero_nacional BETWEEN 1 AND 9999),
  CONSTRAINT ck_pokemon_altura CHECK (altura_m > 0),
  CONSTRAINT ck_pokemon_peso   CHECK (peso_kg > 0),
  CONSTRAINT fk_pokemon_genero FOREIGN KEY (id_genero)
    REFERENCES genero (id_genero) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE = InnoDB
  COMMENT = 'Entidad central: un registro por especie con sus datos propios.';


-- ---------------------------------------------------------------------
-- 3. TABLAS QUE DEPENDEN DE POKEMON Y DE LOS CATÁLOGOS
-- ---------------------------------------------------------------------

-- Nombre_pokemon: el nombre de cada Pokémon en cada idioma.
-- Un Pokémon tiene varios nombres (es un atributo multivaluado), por eso
-- va en su propia tabla. El UNIQUE(id_pokemon, id_idioma) evita que un
-- Pokémon quede con dos nombres en el mismo idioma.
CREATE TABLE nombre_pokemon (
  id_nombre  INT UNSIGNED     NOT NULL AUTO_INCREMENT COMMENT 'Identificador del nombre. Lo genera MySQL (AUTO_INCREMENT).',
  id_pokemon INT UNSIGNED     NOT NULL COMMENT 'Pokémon al que pertenece el nombre (FK).',
  id_idioma  TINYINT UNSIGNED NOT NULL COMMENT 'Idioma del nombre (FK). UNIQUE(id_pokemon, id_idioma): un nombre por idioma.',
  nombre     VARCHAR(40)      NOT NULL COMMENT 'El nombre escrito en ese idioma (katakana en japonés). Índice para buscar.',
  CONSTRAINT pk_nombre_pokemon PRIMARY KEY (id_nombre),
  CONSTRAINT uq_nombre_pokemon_idioma UNIQUE (id_pokemon, id_idioma),
  CONSTRAINT fk_nombre_pokemon_pokemon FOREIGN KEY (id_pokemon)
    REFERENCES pokemon (id_pokemon) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT fk_nombre_pokemon_idioma FOREIGN KEY (id_idioma)
    REFERENCES idioma (id_idioma) ON DELETE RESTRICT ON UPDATE CASCADE,
  INDEX ix_nombre_pokemon_nombre (nombre)    -- la búsqueda por nombre es la que más se usa
) ENGINE = InnoDB
  COMMENT = 'Nombre de cada Pokémon en cada idioma (atributo multivaluado → tabla propia).';

-- Significado_nombre: qué significa un nombre y de dónde viene.
-- Es una relación 1 a 1 con nombre_pokemon (el UNIQUE en id_nombre lo
-- asegura). Se dejó aparte porque no todos los nombres tienen significado
-- cargado; si fueran columnas de nombre_pokemon quedarían casi todas en NULL.
CREATE TABLE significado_nombre (
  id_significado     INT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT 'Identificador del significado. Lo genera MySQL (AUTO_INCREMENT).',
  id_nombre          INT UNSIGNED NOT NULL COMMENT 'Nombre al que explica (FK con UNIQUE = relación 1:1).',
  significado        VARCHAR(255) NOT NULL COMMENT 'Qué significa el nombre.',
  origen_etimologico VARCHAR(255) NULL COMMENT 'De qué palabras viene. Opcional.',
  CONSTRAINT pk_significado_nombre PRIMARY KEY (id_significado),
  CONSTRAINT uq_significado_nombre UNIQUE (id_nombre),
  CONSTRAINT fk_significado_nombre FOREIGN KEY (id_nombre)
    REFERENCES nombre_pokemon (id_nombre) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE = InnoDB
  COMMENT = 'Significado y origen etimológico de un nombre (relación 1:1 con nombre_pokemon).';

-- Pokemon_tipo: relación N:M entre Pokémon y tipo.
-- Un Pokémon tiene uno o dos tipos. Para controlarlo:
--   - PK(id_pokemon, id_tipo): no se repite el mismo tipo.
--   - UNIQUE(id_pokemon, posicion_tipo): solo un tipo principal y uno secundario.
--   - CHECK posicion_tipo IN (1, 2): no puede haber un tercer tipo.
CREATE TABLE pokemon_tipo (
  id_pokemon    INT UNSIGNED     NOT NULL COMMENT 'Pokémon (parte de la PK compuesta, FK).',
  id_tipo       TINYINT UNSIGNED NOT NULL COMMENT 'Tipo asignado (parte de la PK compuesta, FK).',
  posicion_tipo TINYINT UNSIGNED NOT NULL COMMENT '1 = principal, 2 = secundario. CHECK IN (1,2) y UNIQUE(id_pokemon, posicion_tipo).',
  CONSTRAINT pk_pokemon_tipo PRIMARY KEY (id_pokemon, id_tipo),
  CONSTRAINT uq_pokemon_tipo_posicion UNIQUE (id_pokemon, posicion_tipo),
  CONSTRAINT ck_pokemon_tipo_posicion CHECK (posicion_tipo IN (1, 2)),
  CONSTRAINT fk_pokemon_tipo_pokemon FOREIGN KEY (id_pokemon)
    REFERENCES pokemon (id_pokemon) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT fk_pokemon_tipo_tipo FOREIGN KEY (id_tipo)
    REFERENCES tipo (id_tipo) ON DELETE RESTRICT ON UPDATE CASCADE,
  INDEX ix_pokemon_tipo_tipo (id_tipo)   -- para el filtro de Pokémon por tipo
) ENGINE = InnoDB
  COMMENT = 'Tipos de cada Pokémon (N:M) con su posición: 1 principal, 2 secundario.';

-- Ataque: cada movimiento con su tipo, categoría, poder y precisión.
--   - poder queda NULL en los ataques de estado (no hacen daño) y
--     precision_ataque queda NULL en los que nunca fallan. Se usó NULL y no
--     0 porque 0 sería un valor real y aquí el dato no aplica.
--   - La columna se llama precision_ataque porque "precision" es palabra
--     reservada en MySQL.
CREATE TABLE ataque (
  id_ataque        SMALLINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT 'Identificador del ataque. Lo genera MySQL (AUTO_INCREMENT).',
  nombre_ataque    VARCHAR(50)       NOT NULL COMMENT 'Nombre del ataque en español. Único.',
  id_tipo          TINYINT UNSIGNED  NOT NULL COMMENT 'Tipo del ataque (FK a tipo).',
  id_categoria     TINYINT UNSIGNED  NOT NULL COMMENT 'Categoría del ataque (FK a categoria_ataque).',
  poder            TINYINT UNSIGNED  NULL COMMENT 'Poder de 1 a 250 (CHECK). NULL en ataques de estado: no aplica.',
  precision_ataque TINYINT UNSIGNED  NULL COMMENT 'Precisión de 1 a 100 % (CHECK). NULL = nunca falla (la fuente trae 0).',
  CONSTRAINT pk_ataque PRIMARY KEY (id_ataque),
  CONSTRAINT uq_ataque_nombre UNIQUE (nombre_ataque),
  CONSTRAINT ck_ataque_poder     CHECK (poder BETWEEN 1 AND 250),
  CONSTRAINT ck_ataque_precision CHECK (precision_ataque BETWEEN 1 AND 100),
  CONSTRAINT fk_ataque_tipo FOREIGN KEY (id_tipo)
    REFERENCES tipo (id_tipo) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_ataque_categoria FOREIGN KEY (id_categoria)
    REFERENCES categoria_ataque (id_categoria) ON DELETE RESTRICT ON UPDATE CASCADE,
  -- Índice por tipo y poder: lo usan el ranking de ataques por tipo
  -- (consulta 12) y el ataque más fuerte de cada tipo (consulta 9).
  INDEX ix_ataque_tipo_poder (id_tipo, poder)
) ENGINE = InnoDB
  COMMENT = 'Catálogo de ataques con su tipo, categoría, poder y precisión.';

-- Pokemon_ataque: relación N:M, qué ataques puede aprender cada Pokémon.
CREATE TABLE pokemon_ataque (
  id_pokemon INT UNSIGNED      NOT NULL COMMENT 'Pokémon que aprende el ataque (PK compuesta, FK).',
  id_ataque  SMALLINT UNSIGNED NOT NULL COMMENT 'Ataque aprendido (PK compuesta, FK).',
  CONSTRAINT pk_pokemon_ataque PRIMARY KEY (id_pokemon, id_ataque),
  CONSTRAINT fk_pokemon_ataque_pokemon FOREIGN KEY (id_pokemon)
    REFERENCES pokemon (id_pokemon) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT fk_pokemon_ataque_ataque FOREIGN KEY (id_ataque)
    REFERENCES ataque (id_ataque) ON DELETE RESTRICT ON UPDATE CASCADE,
  INDEX ix_pokemon_ataque_ataque (id_ataque)   -- para buscar qué Pokémon aprenden un ataque
) ENGINE = InnoDB
  COMMENT = 'Ataques que aprende cada Pokémon (N:M).';

-- Pokemon_habilidad: relación N:M con un dato propio, es_oculta.
-- es_oculta va aquí y no en habilidad porque depende de la pareja: la
-- misma habilidad puede ser oculta para un Pokémon y normal para otro (2FN).
CREATE TABLE pokemon_habilidad (
  id_pokemon   INT UNSIGNED      NOT NULL COMMENT 'Pokémon (PK compuesta, FK).',
  id_habilidad SMALLINT UNSIGNED NOT NULL COMMENT 'Habilidad (PK compuesta, FK).',
  es_oculta    BOOLEAN           NOT NULL DEFAULT FALSE COMMENT 'TRUE si es habilidad oculta. DEFAULT FALSE.',
  CONSTRAINT pk_pokemon_habilidad PRIMARY KEY (id_pokemon, id_habilidad),
  CONSTRAINT fk_pokemon_habilidad_pokemon FOREIGN KEY (id_pokemon)
    REFERENCES pokemon (id_pokemon) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT fk_pokemon_habilidad_habilidad FOREIGN KEY (id_habilidad)
    REFERENCES habilidad (id_habilidad) ON DELETE RESTRICT ON UPDATE CASCADE,
  INDEX ix_pokemon_habilidad_habilidad (id_habilidad)
) ENGINE = InnoDB
  COMMENT = 'Habilidades de cada Pokémon (N:M) e indicador de habilidad oculta.';

-- Evolucion: relación de pokemon consigo misma (recursiva).
--   - UNIQUE en id_pokemon_evolucion: cada Pokémon viene de una sola
--     preevolución.
--   - id_pokemon_base no es UNIQUE porque un Pokémon puede evolucionar en
--     varios (Eevee tiene 8 evoluciones).
--   - Que un Pokémon no evolucione en sí mismo se valida con un trigger
--     (02_logica.sql). Primero se intentó con un CHECK, pero MySQL no deja
--     poner CHECK en columnas que tienen ON DELETE CASCADE.
CREATE TABLE evolucion (
  id_evolucion         SMALLINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT 'Identificador de la evolución. Lo genera MySQL (AUTO_INCREMENT).',
  id_pokemon_base      INT UNSIGNED      NOT NULL COMMENT 'Pokémon que evoluciona (preevolución, FK a pokemon).',
  id_pokemon_evolucion INT UNSIGNED      NOT NULL COMMENT 'Pokémon resultante (FK a pokemon). UNIQUE: cada Pokémon tiene una sola preevolución.',
  id_metodo            TINYINT UNSIGNED  NOT NULL COMMENT 'Cómo evoluciona (FK a metodo_evolucion).',
  nivel_minimo         TINYINT UNSIGNED  NULL COMMENT 'Nivel necesario (1 a 100, CHECK). NULL si el método no usa nivel.',
  CONSTRAINT pk_evolucion PRIMARY KEY (id_evolucion),
  CONSTRAINT uq_evolucion_destino UNIQUE (id_pokemon_evolucion),
  CONSTRAINT ck_evolucion_nivel CHECK (nivel_minimo BETWEEN 1 AND 100),
  CONSTRAINT fk_evolucion_base FOREIGN KEY (id_pokemon_base)
    REFERENCES pokemon (id_pokemon) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT fk_evolucion_destino FOREIGN KEY (id_pokemon_evolucion)
    REFERENCES pokemon (id_pokemon) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT fk_evolucion_metodo FOREIGN KEY (id_metodo)
    REFERENCES metodo_evolucion (id_metodo) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE = InnoDB
  COMMENT = 'Relación recursiva Pokémon → Pokémon: de quién evoluciona cada uno, cómo y a qué nivel.';

-- Variante_color: Normal y Shiny, máximo una de cada una por Pokémon.
-- Se usó VARCHAR con CHECK en lugar de ENUM porque CHECK es SQL estándar
-- y agregar otro valor después es más sencillo.
CREATE TABLE variante_color (
  id_variante INT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT 'Identificador de la variante. Lo genera MySQL (AUTO_INCREMENT).',
  id_pokemon  INT UNSIGNED NOT NULL COMMENT 'Pokémon de la variante (FK).',
  tipo_color  VARCHAR(6)   NOT NULL COMMENT 'Normal o Shiny (CHECK). UNIQUE(id_pokemon, tipo_color).',
  disponible  BOOLEAN      NOT NULL DEFAULT TRUE COMMENT 'Si la variante se puede obtener en los juegos. DEFAULT TRUE.',
  CONSTRAINT pk_variante_color PRIMARY KEY (id_variante),
  CONSTRAINT uq_variante_pokemon_color UNIQUE (id_pokemon, tipo_color),
  CONSTRAINT ck_variante_tipo_color CHECK (tipo_color IN ('Normal', 'Shiny')),
  CONSTRAINT fk_variante_pokemon FOREIGN KEY (id_pokemon)
    REFERENCES pokemon (id_pokemon) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE = InnoDB
  COMMENT = 'Variantes de color de cada Pokémon: Normal y Shiny.';

-- Imagen: depende de la variante (la imagen normal y la shiny son distintas).
-- Se guarda solo la URL de la API de imágenes, no el archivo. Es lo único
-- que el proyecto toma de afuera.
CREATE TABLE imagen (
  id_imagen      INT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT 'Identificador de la imagen. Lo genera MySQL (AUTO_INCREMENT).',
  id_variante    INT UNSIGNED NOT NULL COMMENT 'Variante a la que pertenece la imagen (FK).',
  url_imagen     VARCHAR(255) NOT NULL COMMENT 'URL de la imagen en la API pública de imágenes. Única.',
  formato_imagen VARCHAR(5)   NOT NULL COMMENT 'Extensión del archivo: png, jpg, gif, webp o svg (CHECK) y debe coincidir con la extensión de la URL (CHECK).',
  CONSTRAINT pk_imagen PRIMARY KEY (id_imagen),
  CONSTRAINT uq_imagen_url UNIQUE (url_imagen),
  CONSTRAINT ck_imagen_formato CHECK (formato_imagen IN ('png', 'jpg', 'gif', 'webp', 'svg')),
  -- El formato tiene que ser igual a la extensión de la URL, para que no
  -- quede por ejemplo formato 'jpg' con una URL que termina en .png
  CONSTRAINT ck_imagen_formato_url CHECK (url_imagen LIKE CONCAT('%.', formato_imagen)),
  CONSTRAINT fk_imagen_variante FOREIGN KEY (id_variante)
    REFERENCES variante_color (id_variante) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE = InnoDB
  COMMENT = 'Imágenes de cada variante (URL de la API de imágenes).';

-- Subregion: una región tiene varias subregiones (1:N), por ejemplo las
-- islas de Alola o las zonas de Kalos.
CREATE TABLE subregion (
  id_subregion     SMALLINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT 'Identificador de la subregión. Lo genera MySQL (AUTO_INCREMENT).',
  id_region        TINYINT UNSIGNED  NOT NULL COMMENT 'Región principal (FK a region).',
  nombre_subregion VARCHAR(40)       NOT NULL COMMENT 'Nombre de la zona. UNIQUE(id_region, nombre_subregion).',
  CONSTRAINT pk_subregion PRIMARY KEY (id_subregion),
  CONSTRAINT uq_subregion_region_nombre UNIQUE (id_region, nombre_subregion),
  CONSTRAINT fk_subregion_region FOREIGN KEY (id_region)
    REFERENCES region (id_region) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE = InnoDB
  COMMENT = 'Zonas internas de una región (islas de Alola, zonas de Kalos, expansiones de Galar y Paldea).';

-- Pokedex_regional: una región puede tener varias Pokédex (por ejemplo
-- Johto original y Johto de los remakes), entonces es 1:N con región.
-- RESTRICT: no se puede borrar una región que tenga Pokédex.
CREATE TABLE pokedex_regional (
  id_pokedex_regional SMALLINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT 'Identificador de la Pokédex. Lo genera MySQL (AUTO_INCREMENT).',
  id_region           TINYINT UNSIGNED  NOT NULL COMMENT 'Región a la que pertenece (FK a region).',
  nombre_pokedex      VARCHAR(60)       NOT NULL COMMENT 'Nombre de la Pokédex (p. ej. Kanto (Rojo/Azul/Amarillo)). Único.',
  CONSTRAINT pk_pokedex_regional PRIMARY KEY (id_pokedex_regional),
  CONSTRAINT uq_pokedex_regional_nombre UNIQUE (nombre_pokedex),
  CONSTRAINT fk_pokedex_regional_region FOREIGN KEY (id_region)
    REFERENCES region (id_region) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE = InnoDB
  COMMENT = 'Catálogo de Pokédex regionales (una región puede tener varias).';

-- Pokemon_pokedex_regional: aquí queda la relación N:M entre Pokémon y
-- región. Un Pokémon aparece en varias regiones (por medio de sus Pokédex)
-- y una región tiene muchos Pokémon.
--   - numero_regional depende de la pareja (Pokémon, Pokédex): Pikachu es
--     el 25 en Kanto pero tiene otro número en otras Pokédex (2FN).
--   - No se creó también una tabla pokemon_region, porque esa información
--     ya sale de esta tabla (pokédex -> región). Guardarla dos veces podría
--     hacer que las dos se contradigan. Para consultarla fácil está la
--     vista vw_pokemon_region.
CREATE TABLE pokemon_pokedex_regional (
  id_pokemon          INT UNSIGNED      NOT NULL COMMENT 'Pokémon (PK compuesta, FK).',
  id_pokedex_regional SMALLINT UNSIGNED NOT NULL COMMENT 'Pokédex regional (PK compuesta, FK).',
  numero_regional     SMALLINT UNSIGNED NOT NULL COMMENT 'Número del Pokémon en esa Pokédex. UNIQUE(id_pokedex_regional, numero_regional).',
  CONSTRAINT pk_pokemon_pokedex_regional PRIMARY KEY (id_pokemon, id_pokedex_regional),
  CONSTRAINT uq_pokedex_numero_regional UNIQUE (id_pokedex_regional, numero_regional),
  CONSTRAINT fk_ppr_pokemon FOREIGN KEY (id_pokemon)
    REFERENCES pokemon (id_pokemon) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT fk_ppr_pokedex FOREIGN KEY (id_pokedex_regional)
    REFERENCES pokedex_regional (id_pokedex_regional) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE = InnoDB
  COMMENT = 'Número de cada Pokémon dentro de cada Pokédex regional. Materializa la N:M Pokémon–región.';

-- Pokemon_subregion: relación N:M entre Pokémon y subregión.
-- No lleva id_region: la región se saca por subregion -> region. Si se
-- guardara aquí sería una dependencia transitiva (no cumple 3FN).
CREATE TABLE pokemon_subregion (
  id_pokemon   INT UNSIGNED      NOT NULL COMMENT 'Pokémon (PK compuesta, FK).',
  id_subregion SMALLINT UNSIGNED NOT NULL COMMENT 'Subregión que habita (PK compuesta, FK).',
  CONSTRAINT pk_pokemon_subregion PRIMARY KEY (id_pokemon, id_subregion),
  CONSTRAINT fk_pokemon_subregion_pokemon FOREIGN KEY (id_pokemon)
    REFERENCES pokemon (id_pokemon) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT fk_pokemon_subregion_subregion FOREIGN KEY (id_subregion)
    REFERENCES subregion (id_subregion) ON DELETE RESTRICT ON UPDATE CASCADE,
  INDEX ix_pokemon_subregion_subregion (id_subregion)
) ENGINE = InnoDB
  COMMENT = 'Pokémon que habitan cada subregión (N:M).';


-- ---------------------------------------------------------------------
-- 4. AUDITORÍA
-- ---------------------------------------------------------------------

-- Auditoria_borrado: la llenan los triggers de borrado (02_logica.sql).
-- Guarda qué se borró, quién lo hizo y cuándo.
-- Esta tabla no tiene FK hacia pokemon ni ataque a propósito: el registro
-- que se borró ya no existe y la auditoría tiene que quedar igual.
CREATE TABLE auditoria_borrado (
  id_auditoria   INT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT 'Identificador del registro de auditoría. Lo genera MySQL (AUTO_INCREMENT).',
  tabla_afectada VARCHAR(40)  NOT NULL COMMENT 'Tabla en la que se borró (pokemon o ataque).',
  id_registro    INT UNSIGNED NOT NULL COMMENT 'Id del registro borrado (sin FK a propósito: el registro ya no existe).',
  detalle        VARCHAR(255) NOT NULL COMMENT 'Qué se borró, en texto legible (número y nombre).',
  usuario        VARCHAR(100) NOT NULL COMMENT 'Usuario de MySQL que borró (lo escribe el trigger con USER()).',
  fecha_borrado  DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT 'Cuándo se borró. DEFAULT CURRENT_TIMESTAMP. Indexada.',
  CONSTRAINT pk_auditoria_borrado PRIMARY KEY (id_auditoria),
  INDEX ix_auditoria_fecha (fecha_borrado)   -- para consultar lo último que se borró
) ENGINE = InnoDB
  COMMENT = 'Bitácora de borrados: quién, cuándo y qué se eliminó.';
