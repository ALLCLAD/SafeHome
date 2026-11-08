package com.safehome.wrappers;

import com.fasterxml.jackson.annotation.JsonInclude;
import io.swagger.v3.oas.annotations.media.Schema;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.Instant;

/**
 * Enveloppe standardisée pour toutes les réponses HTTP de l'API SafeHome.
 * Garantit un format prédictible et unifié pour les clients mobiles et Web.
 *
 * @param <T> Le type de donnée métier transporté.
 */
@Data
@Builder
@AllArgsConstructor
@NoArgsConstructor
@JsonInclude(JsonInclude.Include.NON_NULL)
@Schema(description = "Wrapper générique pour les réponses de l'API")
public class ApiResponse<T> {

    @Schema(description = "Indique si la requête a abouti avec succès", example = "true")
    @Builder.Default
    private boolean success = true;

    @Schema(description = "Message informatif ou descriptif", example = "Opération effectuée avec succès")
    private String message;

    @Schema(description = "Charge utile de la réponse")
    private T data;

    @Schema(description = "Horodatage UTC de la réponse", example = "2026-11-08T04:45:00Z")
    @Builder.Default
    private String timestamp = Instant.now().toString();

    public static <T> ApiResponse<T> ok(T data) {
        return ApiResponse.<T>builder()
                .success(true)
                .message("Succès")
                .data(data)
                .timestamp(Instant.now().toString())
                .build();
    }

    public static <T> ApiResponse<T> ok(String message, T data) {
        return ApiResponse.<T>builder()
                .success(true)
                .message(message)
                .data(data)
                .timestamp(Instant.now().toString())
                .build();
    }

    public static <T> ApiResponse<T> created(String message, T data) {
        return ApiResponse.<T>builder()
                .success(true)
                .message(message)
                .data(data)
                .timestamp(Instant.now().toString())
                .build();
    }

    public static <T> ApiResponse<T> error(String message) {
        return ApiResponse.<T>builder()
                .success(false)
                .message(message)
                .data(null)
                .timestamp(Instant.now().toString())
                .build();
    }
}
