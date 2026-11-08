package com.safehome.exception;

import io.swagger.v3.oas.annotations.media.Schema;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.Instant;

/**
 * Modèle unifié pour les réponses d'erreur HTTP retournées par l'API.
 */
@Data
@Builder
@AllArgsConstructor
@NoArgsConstructor
@Schema(description = "Structure détaillée des erreurs d'API")
public class ApiError {

    @Schema(description = "Code de statut HTTP", example = "404")
    private int status;

    @Schema(description = "Description standard HTTP", example = "Not Found")
    private String error;

    @Schema(description = "Message détaillé de l'erreur", example = "Équipement introuvable avec l'id : 999")
    private String message;

    @Schema(description = "Horodatage de l'incident", example = "2026-11-08T04:45:00Z")
    @Builder.Default
    private String timestamp = Instant.now().toString();
}
