package com.safehome.dto.response.routine;

import com.safehome.model.Routine;
import com.safehome.model.enums.TriggerType;
import io.swagger.v3.oas.annotations.media.Schema;

/**
 * DTO record représentant une routine ou automatisation (Écran 3).
 *
 * @param id Identifiant de la routine.
 * @param name Nom descriptif de la routine.
 * @param triggerType Type de déclencheur (TIME ou EVENT).
 * @param cronExpression Expression temporelle cron (si triggerType = TIME).
 * @param conditionExpr Condition logique (si triggerType = EVENT).
 * @param actionPayload Payload d'action à appliquer.
 * @param isActive Indique si la routine est active.
 */
@Schema(description = "Représentation d'une routine programmée")
public record RoutineResponse(
        @Schema(description = "Identifiant de la routine", example = "1")
        Long id,

        @Schema(description = "Nom de la routine", example = "Extinction 23h")
        String name,

        @Schema(description = "Type de déclencheur", example = "TIME")
        TriggerType triggerType,

        @Schema(description = "Expression cron")
        String cronExpression,

        @Schema(description = "Expression de condition")
        String conditionExpr,

        @Schema(description = "Payload d'action exécuté")
        String actionPayload,

        @Schema(description = "Statut actif ou non")
        Boolean isActive
) {
    public static RoutineResponse fromEntity(Routine routine) {
        return new RoutineResponse(
                routine.getId(),
                routine.getName(),
                routine.getTriggerType(),
                routine.getCronExpression(),
                routine.getConditionExpr(),
                routine.getActionPayload(),
                routine.getIsActive()
        );
    }
}
