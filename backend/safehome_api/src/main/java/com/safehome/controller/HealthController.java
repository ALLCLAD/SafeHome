package com.safehome.controller;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.time.Instant;
import java.util.Map;

/**
 * Endpoint public de supervision.
 * Utilisé par la maquette 3D pour réveiller l'instance Render (plan gratuit mis en veille)
 * et vérifier qu'elle partage le même préfixe de topics MQTT.
 */
@RestController
@RequestMapping("/api/health")
public class HealthController {

    // Préfixe des topics MQTT (doit être identique à celui de la maquette 3D)
    @Value("${mqtt.topic.prefix:safehome_charo_x789}")
    private String topicPrefix;

    /**
     * Indique que l'API est démarrée.
     *
     * @return Statut, préfixe MQTT et horodatage.
     */
    @GetMapping
    public ResponseEntity<Map<String, Object>> health() {
        return ResponseEntity.ok(Map.of(
                "status", "UP",
                "mqttTopicPrefix", topicPrefix,
                "timestamp", Instant.now().toString()
        ));
    }
}
