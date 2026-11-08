package com.safehome.dto.request.routine;

import com.safehome.model.enums.PresetScenario;
import io.swagger.v3.oas.annotations.media.Schema;
import jakarta.validation.constraints.NotNull;

/**
 * DTO record pour activer un scénario prédéfini en 1 clic (Écran 3).
 *
 * @param scenario Le scénario choisi (DEPART_ABSENCE, NUIT, SECURITE_INCENDIE).
 */
@Schema(description = "Requête de déclenchement d'un scénario prédéfini")
public record TriggerScenarioRequest(
        @Schema(description = "Type de scénario prédéfini", example = "NUIT")
        @NotNull(message = "Le scénario à déclencher est requis")
        PresetScenario scenario
) {
}
