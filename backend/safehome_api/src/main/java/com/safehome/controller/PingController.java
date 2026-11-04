package com.safehome.controller;

import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.Map;

/**
 * Contrôleur REST ultra-léger pour le service de ping externe (ex: UptimeRobot).
 * Répond avec un statut 200 OK sans logique métier ni interaction avec la base de données
 * pour maintenir le serveur actif sur Render et éviter la mise en veille.
 */
@RestController
@RequestMapping("/api/ping")
public class PingController {

    /**
     * Endpoint HTTP GET de ping.
     *
     * @return Statut HTTP 200 OK avec payload JSON {"status": "UP"}.
     */
    @GetMapping
    public ResponseEntity<Map<String, String>> ping() {
        return ResponseEntity.ok(Map.of("status", "UP"));
    }
}
