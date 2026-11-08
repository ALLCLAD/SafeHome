package com.safehome.dto.response.alert;

import com.safehome.model.Alert;
import com.safehome.model.enums.AlertSeverity;
import com.safehome.model.enums.ZoneType;
import io.swagger.v3.oas.annotations.media.Schema;

import java.time.LocalDateTime;

/**
 * DTO record représentant une alerte de sécurité ou incident domestique (Écran 2).
 * Implémenté sous forme de record Java pour garantir l'immutabilité des données d'incident.
 *
 * @param id L'identifiant unique de l'alerte en base de données.
 * @param zone La pièce ou zone concernée par l'alerte (SALON, CUISINE, etc.).
 * @param severity Le niveau de gravité (INFO, WARNING, CRITICAL).
 * @param message Le message descriptif de l'événement (ex: "Fumée détectée !").
 * @param timestamp L'horodatage précis du déclenchement.
 * @param isResolved Indique si l'incident a été acquitté/résolu par l'utilisateur.
 */
@Schema(description = "Représentation d'une alerte ou incident de sécurité")
public record AlertResponse(
        @Schema(description = "Identifiant de l'alerte", example = "1")
        Long id,

        @Schema(description = "Zone géographique concernée", example = "CUISINE")
        ZoneType zone,

        @Schema(description = "Sévérité de l'incident", example = "CRITICAL")
        AlertSeverity severity,

        @Schema(description = "Message de l'alerte", example = "Fumée détectée")
        String message,

        @Schema(description = "Horodatage de l'événement")
        LocalDateTime timestamp,

        @Schema(description = "Statut de résolution", example = "false")
        Boolean isResolved
) {
    public static AlertResponse fromEntity(Alert alert) {
        return new AlertResponse(
                alert.getId(),
                alert.getZone(),
                alert.getSeverity(),
                alert.getMessage(),
                alert.getTimestamp(),
                alert.getIsResolved()
        );
    }
}
