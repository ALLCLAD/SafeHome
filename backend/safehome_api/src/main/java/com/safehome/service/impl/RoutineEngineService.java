package com.safehome.service.impl;

import com.safehome.event.RoutineRunRequestedEvent;
import com.safehome.event.SensorTriggeredEvent;
import com.safehome.model.Routine;
import com.safehome.model.enums.TriggerType;
import com.safehome.repository.DeviceRepository;
import com.safehome.repository.RoutineRepository;
import com.safehome.service.AuditService;
import com.safehome.service.DeviceService;
import com.safehome.service.MqttGatewayService;
import com.safehome.utils.DeviceStateJson;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.event.EventListener;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.scheduling.support.CronExpression;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import tools.jackson.databind.JsonNode;
import tools.jackson.databind.node.ObjectNode;

import java.time.Duration;
import java.time.Instant;
import java.time.ZoneId;
import java.time.ZonedDateTime;
import java.time.temporal.ChronoUnit;
import java.util.Map;
import java.util.Optional;
import java.util.concurrent.ConcurrentHashMap;

/**
 * Moteur d'exécution des routines créées par l'utilisateur.
 *
 * Format attendu (celui de l'application mobile) :
 *  - actionPayload : {"deviceId": 10, "command": {"state": "LOCKED"}, "label": "Fermer porte de Garage"}
 *  - conditionExpr (EVENT) : {"sensorId": 5, "sensorType": "SMOKE_SENSOR", "label": "..."}
 *  - cronExpression (TIME) : cron Spring à 6 champs, ex. "0 0 22 * * ?"
 */
@Service
@RequiredArgsConstructor
@Slf4j
public class RoutineEngineService {

    // Un même capteur peut remonter plusieurs détections rapprochées : une exécution par fenêtre
    private static final Duration EVENT_COOLDOWN = Duration.ofSeconds(30);

    private final RoutineRepository routineRepository;
    private final DeviceRepository deviceRepository;
    private final DeviceService deviceService;
    private final MqttGatewayService mqttGatewayService;
    private final AuditService auditService;

    @Value("${mqtt.topic.prefix:safehome_charo_x789}")
    private String topicPrefix;

    // Fuseau horaire dans lequel les heures des routines sont exprimées
    @Value("${app.timezone:UTC}")
    private String timezone;

    private final Map<Long, Instant> lastRuns = new ConcurrentHashMap<>();

    /**
     * Chaque minute : exécute les routines horaires actives dont le cron correspond à la minute courante.
     */
    @Scheduled(cron = "0 * * * * *")
    @Transactional
    public void runScheduledRoutines() {
        ZonedDateTime minute = ZonedDateTime.now(ZoneId.of(timezone)).truncatedTo(ChronoUnit.MINUTES);

        for (Routine routine : routineRepository.findByTriggerTypeAndIsActiveTrue(TriggerType.TIME)) {
            String cron = routine.getCronExpression();
            if (cron == null || !CronExpression.isValidExpression(cron)) {
                continue;
            }
            ZonedDateTime next = CronExpression.parse(cron).next(minute.minusSeconds(1));
            if (next != null && next.isBefore(minute.plusMinutes(1))) {
                execute(routine, "SYSTEM_ROUTINE");
            }
        }
    }

    /**
     * Routines « Si capteur alors... » : déclenchées au front montant d'un capteur.
     */
    @EventListener
    public void onSensorTriggered(SensorTriggeredEvent event) {
        for (Routine routine : routineRepository.findByTriggerTypeAndIsActiveTrue(TriggerType.EVENT)) {
            Optional<ObjectNode> condition = DeviceStateJson.parseObject(routine.getConditionExpr());
            if (condition.isEmpty() || !matches(condition.get(), event)) {
                continue;
            }
            Instant last = lastRuns.get(routine.getId());
            if (last != null && Duration.between(last, Instant.now()).compareTo(EVENT_COOLDOWN) < 0) {
                continue;
            }
            execute(routine, "CAPTEUR: " + event.deviceName());
        }
    }

    /**
     * Exécution manuelle (POST /api/routines/{id}/run).
     */
    @EventListener
    public void onRunRequested(RoutineRunRequestedEvent event) {
        routineRepository.findById(event.routineId())
                .ifPresent(routine -> execute(routine, event.userEmail()));
    }

    private static boolean matches(ObjectNode condition, SensorTriggeredEvent event) {
        JsonNode sensorId = condition.get("sensorId");
        if (sensorId != null && sensorId.isNumber()) {
            return sensorId.asLong() == event.deviceId();
        }
        JsonNode sensorType = condition.get("sensorType");
        return sensorType != null && sensorType.isString()
                && sensorType.asString().equalsIgnoreCase(event.type().name());
    }

    private void execute(Routine routine, String actor) {
        lastRuns.put(routine.getId(), Instant.now());
        try {
            Optional<ObjectNode> action = DeviceStateJson.parseObject(routine.getActionPayload());
            JsonNode deviceId = action.map(a -> a.get("deviceId")).orElse(null);
            JsonNode command = action.map(a -> a.get("command")).orElse(null);

            if (deviceId != null && deviceId.isNumber() && command != null && !command.isNull()) {
                long id = deviceId.asLong();
                if (deviceRepository.existsById(id)) {
                    String payload = command.isString() ? command.asString() : DeviceStateJson.write(command);
                    deviceService.applyAutomationCommand(id, payload, "ROUTINE: " + routine.getName());
                } else {
                    log.warn("Routine '{}' : équipement #{} introuvable", routine.getName(), id);
                }
            }

            // Notification de la maquette 3D (journal d'événements)
            mqttGatewayService.publish(topicPrefix + "/home/routines/" + routine.getId() + "/run",
                    routine.getActionPayload());
            auditService.log(actor, "EXECUTION_ROUTINE", routine.getName());
            log.info("Routine exécutée : '{}' (par {})", routine.getName(), actor);
        } catch (RuntimeException e) {
            log.error("Échec de la routine '{}' : {}", routine.getName(), e.getMessage());
        }
    }
}
