package com.safehome.dto.request.device;

import io.swagger.v3.oas.annotations.media.Schema;
import jakarta.validation.constraints.NotBlank;

/**
 * DTO record pour ordonner une action ou un changement d'état sur un équipement (Écran 1).
 *
 * @param command Le payload ou instruction à envoyer (ex: "{\"state\":\"ON\"}" ou "ON").
 */
@Schema(description = "Requête d'envoi d'ordre à un actionneur")
public record DeviceCommandRequest(
        @Schema(description = "Commande ou charge utile JSON", example = "ON")
        @NotBlank(message = "La commande d'action est requise")
        String command
) {
}
