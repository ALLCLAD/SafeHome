package com.safehome.controller;

import com.safehome.dto.request.routine.RoutineRequest;
import com.safehome.dto.request.routine.TriggerScenarioRequest;
import com.safehome.dto.response.routine.RoutineResponse;
import com.safehome.dto.response.routine.ScenarioExecutionResult;
import com.safehome.model.enums.PresetScenario;
import com.safehome.service.RoutineService;
import com.safehome.utils.AppConstants;
import com.safehome.utils.SecurityUtils;
import com.safehome.wrappers.ApiResponse;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;

import java.util.List;

/**
 * Contrôleur REST pour les scénarios automatiques et les routines (Écran 3 du cahier des charges).
 */
@RestController
@RequestMapping("/api/routines")
@RequiredArgsConstructor
@Tag(name = "Routines & Scénarios", description = "Activation 1-clic (Départ, Nuit...) et gestion des routines")
public class RoutineController {

    private final RoutineService routineService;

    /**
     * Déclenche un scénario prédéfini en 1 clic.
     */
    @PostMapping("/scenarios/trigger")
    @Operation(summary = "Déclencher un scénario prédéfini en 1 clic (DEPART_ABSENCE, NUIT, SECURITE_INCENDIE)")
    public ResponseEntity<ApiResponse<ScenarioExecutionResult>> triggerScenario(
            @Valid @RequestBody TriggerScenarioRequest request,
            Authentication authentication) {

        String userEmail = SecurityUtils.extractUserEmail(authentication);
        ScenarioExecutionResult result = routineService.triggerPresetScenario(request.scenario(), userEmail);
        return ResponseEntity.ok(ApiResponse.ok(AppConstants.MSG_SCENARIO_TRIGGERED, result));
    }

    /**
     * Raccourci d'activation directe d'un scénario par URL.
     */
    @PostMapping("/scenarios/{scenario}")
    @Operation(summary = "Déclencher directement un scénario prédéfini via son nom dans l'URL")
    public ResponseEntity<ApiResponse<ScenarioExecutionResult>> triggerScenarioByPath(
            @PathVariable PresetScenario scenario,
            Authentication authentication) {

        String userEmail = SecurityUtils.extractUserEmail(authentication);
        ScenarioExecutionResult result = routineService.triggerPresetScenario(scenario, userEmail);
        return ResponseEntity.ok(ApiResponse.ok(AppConstants.MSG_SCENARIO_TRIGGERED, result));
    }

    /**
     * Récupère la liste de toutes les routines programmables configurées.
     */
    @GetMapping
    @Operation(summary = "Lister toutes les routines programmées")
    public ResponseEntity<ApiResponse<List<RoutineResponse>>> getAllRoutines() {
        List<RoutineResponse> routines = routineService.getAllRoutines();
        return ResponseEntity.ok(ApiResponse.ok(routines));
    }

    /**
     * Récupère le détail d'une routine par son identifiant.
     */
    @GetMapping("/{id}")
    @Operation(summary = "Obtenir les détails d'une routine par ID")
    public ResponseEntity<ApiResponse<RoutineResponse>> getRoutineById(@PathVariable Long id) {
        RoutineResponse routine = routineService.getRoutineById(id);
        return ResponseEntity.ok(ApiResponse.ok(routine));
    }

    /**
     * Crée une nouvelle routine automatisée.
     */
    @PostMapping
    @Operation(summary = "Créer une nouvelle routine")
    public ResponseEntity<ApiResponse<RoutineResponse>> createRoutine(
            @Valid @RequestBody RoutineRequest request,
            Authentication authentication) {

        String userEmail = SecurityUtils.extractUserEmail(authentication);
        RoutineResponse created = routineService.createRoutine(request, userEmail);
        return ResponseEntity.status(HttpStatus.CREATED)
                .body(ApiResponse.created("Routine créée avec succès", created));
    }

    /**
     * Modifie une routine existante.
     */
    @PutMapping("/{id}")
    @Operation(summary = "Mettre à jour une routine existante")
    public ResponseEntity<ApiResponse<RoutineResponse>> updateRoutine(
            @PathVariable Long id,
            @Valid @RequestBody RoutineRequest request,
            Authentication authentication) {

        String userEmail = SecurityUtils.extractUserEmail(authentication);
        RoutineResponse updated = routineService.updateRoutine(id, request, userEmail);
        return ResponseEntity.ok(ApiResponse.ok("Routine mise à jour avec succès", updated));
    }

    /**
     * Bascule l'activation active/inactive d'une routine.
     */
    @PatchMapping("/{id}/toggle")
    @Operation(summary = "Activer ou désactiver rapidement une routine")
    public ResponseEntity<ApiResponse<RoutineResponse>> toggleRoutine(
            @PathVariable Long id,
            Authentication authentication) {

        String userEmail = SecurityUtils.extractUserEmail(authentication);
        RoutineResponse toggled = routineService.toggleRoutine(id, userEmail);
        return ResponseEntity.ok(ApiResponse.ok("Statut de la routine modifié avec succès", toggled));
    }

    /**
     * Déclenche manuellement l'exécution immédiate d'une routine.
     */
    @PostMapping("/{id}/run")
    @Operation(summary = "Exécuter immédiatement les actions d'une routine")
    public ResponseEntity<ApiResponse<Void>> executeRoutine(
            @PathVariable Long id,
            Authentication authentication) {

        String userEmail = SecurityUtils.extractUserEmail(authentication);
        routineService.executeRoutine(id, userEmail);
        return ResponseEntity.ok(ApiResponse.ok("Routine exécutée avec succès", null));
    }

    /**
     * Supprime définitivement une routine.
     */
    @DeleteMapping("/{id}")
    @Operation(summary = "Supprimer une routine")
    public ResponseEntity<ApiResponse<Void>> deleteRoutine(
            @PathVariable Long id,
            Authentication authentication) {

        String userEmail = SecurityUtils.extractUserEmail(authentication);
        routineService.deleteRoutine(id, userEmail);
        return ResponseEntity.ok(ApiResponse.ok("Routine supprimée avec succès", null));
    }
}
