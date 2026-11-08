package com.safehome.dto.response.routine;

import com.safehome.model.enums.PresetScenario;
import io.swagger.v3.oas.annotations.media.Schema;

import java.util.List;

/**
 * DTO record détaillant le compte-rendu de l'exécution d'un scénario.
 *
 * @param scenario Le scénario exécuté.
 * @param message Message synthétique de résultat.
 * @param actionsApplied Liste détaillée des actions exécutées sur les équipements.
 */
@Schema(description = "Compte-rendu de l'exécution d'un scénario prédéfini")
public record ScenarioExecutionResult(
        @Schema(description = "Scénario exécuté", example = "DEPART_ABSENCE")
        PresetScenario scenario,

        @Schema(description = "Message de confirmation", example = "Scénario appliqué avec succès")
        String message,

        @Schema(description = "Liste des actions concrètes appliquées sur les équipements")
        List<String> actionsApplied
) {
}
