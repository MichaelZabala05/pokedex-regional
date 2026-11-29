package co.edu.unbosque.pokedex;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;

/**
 * Punto de entrada de la API REST de la Pokédex Regional.
 *
 * Arquitectura en capas:
 *   controller  -> recibe las peticiones HTTP y responde JSON
 *   service     -> reglas de negocio y armado de respuestas (DTO)
 *   repository  -> acceso a datos con Spring Data JPA
 *   entity      -> clases mapeadas a las tablas de MySQL (@Entity, @Table)
 *   dto         -> objetos de respuesta/petición (no se exponen las entidades)
 */
@SpringBootApplication
public class PokedexApplication {

    public static void main(String[] args) {
        SpringApplication.run(PokedexApplication.class, args);
    }
}
