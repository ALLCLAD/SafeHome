package com.safehome.controller;

import com.safehome.dto.response.audit.AuditLogResponse;
import com.safehome.service.AuditService;
import com.safehome.wrappers.ApiResponse;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;

/**
 * Contrôleur REST pour la consultation du journal d'audit (Écran 4 du cahier des charges).
 * Permet de visualiser l'historique complet des actions : qui a fait quoi et à quelle heure.
 */
@RestController
@RequestMapping("/api/audit")
@RequiredArgsConstructor
@Tag(name = "Journal d'Audit", description = "Historique et traçabilité des actions utilisateurs et système")
public class AuditLogController {

    private final AuditService auditService;

    /**
     * Récupère l'intégralité du journal d'audit trié par ordre chronologique inversé.
     */
    @GetMapping
    @Operation(summary = "Consulter l'ensemble du journal d'audit chronologique")
    public ResponseEntity<ApiResponse<List<AuditLogResponse>>> getAllLogs() {
        List<AuditLogResponse> logs = auditService.getAllAuditLogs();
        return ResponseEntity.ok(ApiResponse.ok(logs));
    }

    /**
     * Filtre les logs d'audit par utilisateur.
     */
    @GetMapping("/user/{userId}")
    @Operation(summary = "Filtrer les logs d'audit par identifiant utilisateur")
    public ResponseEntity<ApiResponse<List<AuditLogResponse>>> getLogsByUser(@PathVariable Long userId) {
        List<AuditLogResponse> logs = auditService.getAuditLogsByUser(userId);
        return ResponseEntity.ok(ApiResponse.ok(logs));
    }
}
