package com.safehome.controller;

import com.safehome.dto.request.alert.SimulateIncidentRequest;
import com.safehome.dto.response.alert.AlertResponse;
import com.safehome.model.enums.AlertSeverity;
import com.safehome.model.enums.ZoneType;
import com.safehome.service.AlertService;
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
 * Contrôleur REST pour la sécurité, les alertes et les incidents en temps réel (Écran 2 du cahier des charges).
 */
@RestController
@RequestMapping("/api/alerts")
@RequiredArgsConstructor
@Tag(name = "Sécurité & Alertes", description = "Historique d'alertes, bouton d'urgence et simulation")
public class AlertController {

    private final AlertService alertService;

    /**
     * Récupère l'ensemble des alertes par ordre chronologique inversé.
     */
    @GetMapping
    @Operation(summary = "Consulter l'historique de toutes les alertes")
    public ResponseEntity<ApiResponse<List<AlertResponse>>> getAllAlerts() {
        List<AlertResponse> alerts = alertService.getAllAlerts();
        return ResponseEntity.ok(ApiResponse.ok(alerts));
    }

    /**
     * Récupère uniquement les alertes actives et non résolues.
     */
    @GetMapping("/active")
    @Operation(summary = "Lister les alertes actives nécessitant une intervention")
    public ResponseEntity<ApiResponse<List<AlertResponse>>> getActiveAlerts() {
        List<AlertResponse> alerts = alertService.getActiveAlerts();
        return ResponseEntity.ok(ApiResponse.ok(alerts));
    }

    /**
     * Filtre les alertes par zone du logement.
     */
    @GetMapping("/zone/{zone}")
    @Operation(summary = "Filtrer les alertes par zone de la maison")
    public ResponseEntity<ApiResponse<List<AlertResponse>>> getAlertsByZone(@PathVariable ZoneType zone) {
        List<AlertResponse> alerts = alertService.getAlertsByZone(zone);
        return ResponseEntity.ok(ApiResponse.ok(alerts));
    }

    /**
     * Filtre les alertes par niveau de criticité.
     */
    @GetMapping("/severity/{severity}")
    @Operation(summary = "Filtrer les alertes par degré de sévérité")
    public ResponseEntity<ApiResponse<List<AlertResponse>>> getAlertsBySeverity(@PathVariable AlertSeverity severity) {
        List<AlertResponse> alerts = alertService.getAlertsBySeverity(severity);
        return ResponseEntity.ok(ApiResponse.ok(alerts));
    }

    /**
     * Déclencheur du bouton d'urgence globale (Écran 2).
     */
    @PostMapping("/emergency")
    @Operation(summary = "Bouton d'urgence : déclenche sirène générale et sécurisation")
    public ResponseEntity<ApiResponse<AlertResponse>> triggerEmergency(Authentication authentication) {
        String userEmail = SecurityUtils.extractUserEmail(authentication);
        AlertResponse alert = alertService.triggerEmergency(userEmail);
        return ResponseEntity.status(HttpStatus.CREATED)
                .body(ApiResponse.created("Alarme d'urgence activée avec succès", alert));
    }

    /**
     * Point d'entrée pour la simulation d'incident domestique (Mode Démo).
     */
    @PostMapping("/simulate")
    @Operation(summary = "Mode Démo : simuler un incident (fumée, fuite, intrusion)")
    public ResponseEntity<ApiResponse<AlertResponse>> simulateIncident(
            @Valid @RequestBody SimulateIncidentRequest request,
            Authentication authentication) {

        String userEmail = SecurityUtils.extractUserEmail(authentication);
        AlertResponse alert = alertService.simulateIncident(request, userEmail);
        return ResponseEntity.status(HttpStatus.CREATED)
                .body(ApiResponse.created(AppConstants.MSG_ALERT_TRIGGERED, alert));
    }

    /**
     * Acquitte toutes les alertes actives en une fois.
     */
    @PutMapping("/resolve-all")
    @Operation(summary = "Marquer toutes les alertes actives comme résolues")
    public ResponseEntity<ApiResponse<Integer>> resolveAllAlerts(Authentication authentication) {
        String userEmail = SecurityUtils.extractUserEmail(authentication);
        int count = alertService.resolveAllAlerts(userEmail);
        return ResponseEntity.ok(ApiResponse.ok(count + " alerte(s) résolue(s)", count));
    }

    /**
     * Acquitte / résout une alerte active.
     */
    @PutMapping("/{id}/resolve")
    @Operation(summary = "Marquer une alerte comme résolue")
    public ResponseEntity<ApiResponse<AlertResponse>> resolveAlert(
            @PathVariable Long id,
            Authentication authentication) {

        String userEmail = SecurityUtils.extractUserEmail(authentication);
        AlertResponse alert = alertService.resolveAlert(id, userEmail);
        return ResponseEntity.ok(ApiResponse.ok(AppConstants.MSG_ALERT_RESOLVED, alert));
    }
}
