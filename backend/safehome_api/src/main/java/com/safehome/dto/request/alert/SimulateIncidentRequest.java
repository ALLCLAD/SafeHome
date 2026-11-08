package com.safehome.dto.request.alert;

import com.safehome.model.enums.AlertSeverity;
import com.safehome.model.enums.ZoneType;
import io.swagger.v3.oas.annotations.media.Schema;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;

/**
 * DTO record pour simuler ou déclencher un incident domestique (Mode Démo / Écran 2).
 *
 * @param zone La zone dans laquelle l'incident survient (SALON, CUISINE, etc.).
 * @param severity Le degré de criticité (INFO, WARNING, CRITICAL).
 * @param message Description de l'événement simulé (ex: "Fumée dense détectée en cuisine").
 */
@Schema(description = "Requête de simulation d'un incident de sécurité")
public record SimulateIncidentRequest(
        @Schema(description = "Zone de la maison concernée", example = "CUISINE")
        @NotNull(message = "La zone de l'incident est requise")
        ZoneType zone,

        @Schema(description = "Niveau de sévérité", example = "CRITICAL")
        AlertSeverity severity,

        @Schema(description = "Message descriptif", example = "Fumée détectée dans la cuisine")
        @NotBlank(message = "Le message d'incident est requis")
        String message
) {
}
