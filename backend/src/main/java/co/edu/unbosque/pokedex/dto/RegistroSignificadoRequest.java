package co.edu.unbosque.pokedex.dto;

import com.fasterxml.jackson.annotation.JsonProperty;
import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;

/** Cuerpo de POST /api/significados (RQ-3). */
public record RegistroSignificadoRequest(
        @JsonProperty("numero_nacional")
        @NotNull(message = "El número nacional es obligatorio.")
        @Min(value = 1, message = "El número nacional debe estar entre 1 y 9999.")
        @Max(value = 9999, message = "El número nacional debe estar entre 1 y 9999.")
        Integer numeroNacional,

        @JsonProperty("codigo_idioma")
        @NotBlank(message = "El idioma es obligatorio.")
        String codigoIdioma,

        @JsonProperty("significado")
        @NotBlank(message = "El significado es obligatorio.")
        @Size(max = 255, message = "El significado admite máximo 255 caracteres.")
        String significado,

        @JsonProperty("origen_etimologico")
        @Size(max = 255, message = "El origen etimológico admite máximo 255 caracteres.")
        String origenEtimologico) { }
