package com.safehome.dto.response.audit;

import com.safehome.model.AuditLog;
import io.swagger.v3.oas.annotations.media.Schema;

import java.time.LocalDateTime;

/**
 * DTO record pour restituer les entrées de journal d'audit (Écran 4 du cahier des charges).
 * Répond au besoin de traçabilité : savoir quel utilisateur a agi sur quel équipement et à quel moment.
 *
 * @param id Identifiant de la trace d'audit.
 * @param userEmail Email de l'utilisateur (ou "SYSTEM" si déclencheur automatique).
 * @param action Libellé de l'action entreprise (ex: "COMMAND_LIGHT", "BOUTON_URGENCE_DECLENCHE").
 * @param targetDevice Équipement ou module ciblé.
 * @param timestamp Horodatage de l'événement.
 */
@Schema(description = "Entrée du journal d'audit et de traçabilité")
public record AuditLogResponse(
        @Schema(description = "Identifiant de la trace", example = "1")
        Long id,

        @Schema(description = "Email de l'auteur de l'action", example = "admin@safehome.local")
        String userEmail,

        @Schema(description = "Action réalisée", example = "COMMAND_LIGHT_ON")
        String action,

        @Schema(description = "Équipement ou cible", example = "Lumière Salon")
        String targetDevice,

        @Schema(description = "Horodatage de l'action")
        LocalDateTime timestamp
) {
    public static AuditLogResponse fromEntity(AuditLog log) {
        String email = log.getUser() != null ? log.getUser().getEmail() : "SYSTEM";
        return new AuditLogResponse(
                log.getId(),
                email,
                log.getAction(),
                log.getTargetDevice(),
                log.getTimestamp()
        );
    }
}
