package com.safehome.dto.request.routine;

import com.safehome.model.enums.TriggerType;
import io.swagger.v3.oas.annotations.media.Schema;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;

/**
 * DTO record pour créer ou mettre à jour une routine programmée.
 *
 * @param name Nom de la routine (ex: "Fermeture automatique garage").
 * @param triggerType Type de déclencheur (TIME ou EVENT).
 * @param cronExpression Cron temporelle si TIME.
 * @param conditionExpr Condition d'événement si EVENT.
 * @param actionPayload Actions à exécuter au format texte ou JSON.
 * @param isActive Statut actif ou inactif.
 */
@Schema(description = "Requête de création ou mise à jour d'une routine")
public record RoutineRequest(
        @Schema(description = "Nom de la routine", example = "Extinction nocturne")
        @NotBlank(message = "Le nom de la routine est requis")
        String name,

        @Schema(description = "Type de déclencheur", example = "TIME")
        @NotNull(message = "Le type de déclencheur est requis")
        TriggerType triggerType,

        @Schema(description = "Expression cron si TIME", example = "0 0 23 * * ?")
        String cronExpression,

        @Schema(description = "Condition logique si EVENT", example = "DOOR_OPENED")
        String conditionExpr,

        @Schema(description = "Payload d'action JSON", example = "{\"zone\":\"SALON\",\"action\":\"TURN_OFF\"}")
        @NotBlank(message = "Le payload d'action est requis")
        String actionPayload,

        @Schema(description = "Statut actif ou inactif de la routine", example = "true")
        Boolean isActive
) {
}
