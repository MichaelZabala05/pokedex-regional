# Pokédex Regional — Proyecto final Bases de Datos

MySQL 8 + API Java (Spring Boot 3.5 + JPA/Hibernate, Java 21) + Angular 22.
Cumple el documento "Proyecto Pokédex Regional" (docente David Esteban Rodríguez Gómez) y la matriz RQ-1 a RQ-30.

## Estructura

```
pokedex-nacional/
├── database/
│   ├── 01_estructura.sql              DDL: 22 tablas en 3FN con PK, FK, UNIQUE, NOT NULL, CHECK, DEFAULT e índices
│   ├── 02_logica.sql                  7 triggers (2 de auditoría de borrado), 7 vistas, 1 función,
│   │                                  5 procedimientos con transacción (COMMIT/ROLLBACK)
│   ├── usuario_app.example.sql        plantilla del usuario pokedex_app (copiar como usuario_app.sql, NO se sube)
│   ├── 03_datos.sql                   datos de 1025 Pokémon (tomados una vez de los CSV de PokeAPI)
│   ├── 04_significados.sql            significados de nombres (vía procedimiento)
│   ├── 05_consultas_requerimientos.sql  una consulta por cada RQ
│   ├── 06_pruebas_restricciones.sql   sentencias que DEBEN fallar (evidencia de restricciones)
│   ├── 07_verificacion_3fn.sql        comprobación de dependencias funcionales (3FN)
│   ├── 08_modificaciones.sql          3 UPDATE, 2 DELETE, 3 ALTER, ROLLBACK y capas de alerta de borrado
│   ├── 09_consultas_avanzadas.sql     las 12 consultas avanzadas del documento (+ opcionales)
│   └── 10_diccionario_datos.sql       diccionario de datos leído de la propia base (COMMENT de cada columna)
├── backend/                           API REST Spring Boot (Java 21, Maven)
│   ├── .env.example                   plantilla de credenciales (copiar como .env, NO se sube)
│   └── src/main/java/co/edu/unbosque/pokedex/
│       ├── entity/       clases JPA (@Entity, @Table, @Id, @EmbeddedId) + vista inmutable
│       ├── repository/   TODO el acceso a la BD con @Query (JPQL o nativeQuery) y parámetros
│       ├── service/      lógica de negocio; llama a los procedimientos almacenados
│       ├── controller/   endpoints REST
│       ├── dto/          records de petición y respuesta
│       ├── exception/    manejo central de errores (SQLSTATE → HTTP)
│       └── config/       CORS para Angular
├── frontend/                          Angular (búsqueda, filtros, ficha, crear/editar/eliminar, estadísticas)
└── docs/
    ├── Proyecto_Pokedex_Regional_BD.docx   informe final (plantilla del docente diligenciada)
    ├── ORIGEN_DE_LOS_DATOS.md              de dónde sale cada dato y cómo se transformó
    ├── modelo_conceptual_chen.drawio/.png  MER (notación de Chen)
    ├── modelo_logico.drawio/.png           modelo lógico relacional
    └── modelo_fisico.drawio/.png           modelo físico (tipos MySQL, restricciones e índices)
```

## Cómo ejecutar

1. **Base de datos** (MySQL 8.0.31 o superior, por `INTERSECT`), en este orden:
   ```bash
   mysql -u root -p < database/01_estructura.sql
   mysql -u root -p < database/02_logica.sql
   mysql -u root -p < database/usuario_app.sql      # ver paso 2
   mysql -u root -p < database/03_datos.sql
   mysql -u root -p < database/04_significados.sql
   ```
   Evidencias (opcionales):
   ```bash
   mysql -u root -p --force < database/06_pruebas_restricciones.sql   # todas deben dar ERROR
   mysql -u root -p < database/07_verificacion_3fn.sql
   mysql -u root -p < database/08_modificaciones.sql                  # ejecutar UNA vez
   mysql -u root -p < database/09_consultas_avanzadas.sql
   mysql -u root -p < database/10_diccionario_datos.sql
   ```
   Si después de 08 quiere los datos originales, vuelva a correr 01 a 04.

2. **Credenciales** (fuera del repositorio; hágalo antes de correr `usuario_app.sql`):
   ```bash
   copy database\usuario_app.example.sql database\usuario_app.sql   # Windows (cp en Linux/Mac)
   copy backend\.env.example backend\.env
   ```
   Ponga la **misma contraseña** en los dos archivos (en lugar de `CAMBIE_ESTA_CLAVE`).
   Ambos están en `.gitignore`. `application.properties` lee `DB_HOST`, `DB_PORT`, `DB_NAME`,
   `DB_USER` y `DB_PASSWORD` desde `.env`. El usuario `pokedex_app` solo tiene `SELECT` y `EXECUTE`.

3. **API** (Java 21 + Maven):
   ```bash
   mvn spring-boot:run         # http://localhost:3000/api/salud
   ```

4. **Angular**:
   ```bash
   cd frontend
   npm install
   npx ng serve                # http://localhost:4200
   ```

5. **Celular (RQ-30)**: misma red WiFi. Cambiar `API_URL` en `frontend/src/app/core/config.ts`
   por `http://IP-DEL-PC:3000/api` y ejecutar `npx ng serve --host 0.0.0.0`.

## Endpoints

| Método | Ruta | Uso |
|---|---|---|
| GET | /api/pokemon?q&regiones&tipo&genero&ataque&pagina&limite | listado con búsqueda y filtros combinados |
| GET | /api/pokemon/buscar?q= | búsqueda rápida |
| GET | /api/pokemon/{numero} | ficha completa (ataques, género, evolución, nombres, regiones) |
| POST | /api/pokemon | crear (sp_registrar_pokemon) |
| PUT | /api/pokemon/{numero} | editar (sp_actualizar_pokemon) |
| DELETE | /api/pokemon/{numero} | eliminar con auditoría (sp_eliminar_pokemon) |
| POST | /api/significados | registrar significado de un nombre |
| GET | /api/tipos, /api/ataques, /api/generos, /api/idiomas, /api/regiones | catálogos |
| GET | /api/pokedex/{id}/pokemon, /api/subregiones/{id}/pokemon | Pokémon por Pokédex / subregión |
| GET | /api/auditoria | registro de borrados |
| GET | /api/estadisticas?minimo&top, /api/estadisticas/compartidos?region1&region2 | consultas avanzadas |
| GET | /api/salud, /api/resumen | estado y portada |

Todos los datos se cargan por scripts SQL (01 a 04). La única API externa son las imágenes: la base guarda
la URL de cada imagen y el navegador la descarga. No hay audio.
Para registrar un Pokémon solo se pide el nombre en español; los nombres en otros idiomas vienen de los scripts.
Fuente de los datos: CSV públicos de PokeAPI (https://pokeapi.co).
