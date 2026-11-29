package co.edu.unbosque.pokedex.dto;

import com.fasterxml.jackson.annotation.JsonProperty;
import jakarta.validation.constraints.DecimalMax;
import jakarta.validation.constraints.DecimalMin;
import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;

import java.math.BigDecimal;

/**
 * Cuerpo de POST /api/pokemon (crear) y PUT /api/pokemon/{numero} (editar).
 * En la edición se ignora numero_nacional: el número no se puede cambiar.
 * Estas validaciones son una primera barrera; las reglas reales (número
 * único, tipos y género existentes, altura y peso positivos) las hace
 * cumplir la base de datos.
 */
public record RegistroPokemonRequest(
        @JsonProperty("numero_nacional")
        @Min(value = 1, message = "El número nacional debe estar entre 1 y 9999.")
        @Max(value = 9999, message = "El número nacional debe estar entre 1 y 9999.")
        Integer numeroNacional,

        @JsonProperty("nombre_latino")
        @NotBlank(message = "El nombre latino es obligatorio.")
        @Size(max = 40, message = "El nombre latino admite máximo 40 caracteres.")
        String nombreLatino,

        @JsonProperty("tipo_principal")
        @NotBlank(message = "El tipo principal es obligatorio.")
        String tipoPrincipal,

        @JsonProperty("tipo_secundario")
        String tipoSecundario,

        @JsonProperty("genero")
        @NotBlank(message = "El género es obligatorio.")
        String genero,

        @JsonProperty("altura_m")
        @NotNull(message = "La altura es obligatoria.")
        @DecimalMin(value = "0.1", message = "La altura debe ser mayor que 0.")
        @DecimalMax(value = "999.9", message = "La altura máxima es 999.9 m.")
        BigDecimal alturaM,

        @JsonProperty("peso_kg")
        @NotNull(message = "El peso es obligatorio.")
        @DecimalMin(value = "0.1", message = "El peso debe ser mayor que 0.")
        @DecimalMax(value = "9999.9", message = "El peso máximo es 9999.9 kg.")
        BigDecimal pesoKg,

        @JsonProperty("descripcion")
        @Size(max = 500, message = "La descripción admite máximo 500 caracteres.")
        String descripcion) { }
