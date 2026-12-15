package com.safehome.service.impl;

import com.safehome.dto.request.device.DeviceCommandRequest;
import com.safehome.dto.response.device.DeviceResponse;
import com.safehome.event.AlertCreatedEvent;
import com.safehome.event.SensorTriggeredEvent;
import com.safehome.exception.ResourceNotFoundException;
import com.safehome.model.Alert;
import com.safehome.model.Device;
import com.safehome.model.enums.AlertSeverity;
import com.safehome.model.enums.DeviceType;
import com.safehome.model.enums.PresetScenario;
import com.safehome.model.enums.ZoneType;
import com.safehome.repository.AlertRepository;
import com.safehome.repository.DeviceRepository;
import com.safehome.service.AuditService;
import com.safehome.service.DeviceService;
import com.safehome.service.MqttGatewayService;
import com.safehome.service.RoutineService;
import com.safehome.utils.DeviceStateJson;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.context.ApplicationEventPublisher;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Duration;
import java.time.Instant;
import java.time.LocalDateTime;
import java.util.EnumSet;
import java.util.List;
import java.util.Map;
import java.util.NoSuchElementException;
import java.util.Set;
import java.util.concurrent.ConcurrentHashMap;
import java.util.regex.Pattern;

/**
 * Implémentation du service DeviceService.
 * Gère le cycle de vie et l'état en BDD des appareils, coordonne la publication
 * des commandes via MQTT et journalise chaque interaction dans l'AuditLog.
 */
@Service
@RequiredArgsConstructor
@Slf4j
public class DeviceServiceImpl implements DeviceService {

    // Repository Spring Data pour la table devices
    private final DeviceRepository deviceRepository;

    // Passerelle MQTT dédiée aux échanges réseau avec le broker
    private final MqttGatewayService mqttGatewayService;

    // Service d'audit traçant les ordres de commande émis par les utilisateurs
    private final AuditService auditService;

    // Repository des alertes, alimenté par les capteurs remontant une détection via MQTT
    private final AlertRepository alertRepository;

    // Service des scénarios, pour la règle automatique "Si fumée -> Sécurité Incendie"
    private final RoutineService routineService;

    // Publication des événements internes (routines EVENT, notifications push)
    private final ApplicationEventPublisher eventPublisher;

    // Actionneurs dont l'état est republié vers la maquette lors d'une demande de synchronisation
    private static final Set<DeviceType> ACTUATORS =
            EnumSet.of(DeviceType.LIGHT, DeviceType.LOCK, DeviceType.SHUTTER, DeviceType.THERMOSTAT);

    // Capteurs pouvant lever une alerte
    private static final Set<DeviceType> SENSORS =
            EnumSet.of(DeviceType.SMOKE_SENSOR, DeviceType.WATER_LEAK, DeviceType.PIR);

    /*
     * Plusieurs maquettes 3D peuvent être ouvertes : chacune renvoie son /status, parfois
     * jusqu'à 2 s après l'ordre. Pendant ce délai de grâce, un statut qui ne correspond pas
     * à la dernière commande est l'écho d'un ordre précédent : il est ignoré.
     */
    private static final Duration COMMAND_GRACE = Duration.ofSeconds(5);

    private final Map<Long, PendingCommand> pendingCommands = new ConcurrentHashMap<>();

    private record PendingCommand(String payload, Instant sentAt) {
    }

    // Fenêtre anti-doublon : une alerte déjà créée (ex: /api/alerts/simulate) n'est pas recréée
    private static final long ALERT_DEDUP_SECONDS = 30;

    private static final Pattern SMOKE_ALERT = Pattern.compile("\"alert\"\\s*:\\s*true");
    private static final Pattern WATER_ALERT = Pattern.compile("\"(leak_detected|alert)\"\\s*:\\s*true");
    private static final Pattern MOTION_ALERT = Pattern.compile("\"(motion|alert)\"\\s*:\\s*true");

    /**
     * Retourne la totalité des appareils du domicile.
     *
     * @return Liste de DeviceResponse immuables.
     */
    @Override
    @Transactional(readOnly = true)
    public List<DeviceResponse> getAllDevices() {
        // Recherche tous les équipements et les convertit en DTO record
        return deviceRepository.findAll().stream()
                .map(DeviceResponse::fromEntity)
                .toList();
    }

    /**
     * Filtre les équipements par zone (SALON, CUISINE, etc.).
     *
     * @param zone La zone choisie.
     * @return Liste de DeviceResponse de cette zone.
     */
    @Override
    @Transactional(readOnly = true)
    public List<DeviceResponse> getDevicesByZone(ZoneType zone) {
        // Requête par zone puis conversion en DTO record
        return deviceRepository.findByZone(zone).stream()
                .map(DeviceResponse::fromEntity)
                .toList();
    }

    /**
     * Filtre les équipements par type matériel (LIGHT, PIR, etc.).
     *
     * @param type Le type sélectionné.
     * @return Liste de DeviceResponse correspondants.
     */
    @Override
    @Transactional(readOnly = true)
    public List<DeviceResponse> getDevicesByType(DeviceType type) {
        // Requête par type puis conversion en DTO record
        return deviceRepository.findByType(type).stream()
                .map(DeviceResponse::fromEntity)
                .toList();
    }

    /**
     * Récupère un appareil spécifique par son identifiant unique.
     *
     * @param id L'identifiant de l'appareil.
     * @return Le DeviceResponse trouvé.
     */
    @Override
    @Transactional(readOnly = true)
    public DeviceResponse getDeviceById(Long id) {
        // Recherche en base avec exception si non trouvé
        Device device = deviceRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Équipement non trouvé avec l'id : " + id));

        // Conversion en DTO record
        return DeviceResponse.fromEntity(device);
    }

    /**
     * Reçoit un ordre de commande depuis l'application mobile Flutter, met à jour
     * la base de données, transmet la commande MQTT et enregistre une ligne d'audit.
     *
     * @param id L'identifiant de l'appareil commandé.
     * @param request Le payload de la commande (ex: "{\"state\":\"ON\"}").
     * @param userEmail L'email de l'utilisateur authentifié ayant déclenché l'ordre.
     * @return Le DeviceResponse actualisé.
     */
    @Override
    @Transactional
    public DeviceResponse sendCommand(Long id, DeviceCommandRequest request, String userEmail) {
        // Récupération de l'appareil en BDD
        Device device = deviceRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Équipement introuvable avec l'id : " + id));

        return applyCommand(device, request.command(), userEmail, "COMMAND_" + device.getType().name());
    }

    @Override
    @Transactional
    public void applyAutomationCommand(Long id, String command, String actor) {
        Device device = deviceRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Équipement introuvable avec l'id : " + id));
        applyCommand(device, command, actor, "ROUTINE_" + device.getType().name());
    }

    /**
     * Logique commune des commandes : fusion dans l'état courant (une commande partielle
     * ne doit pas effacer la luminosité ou la température mesurée), MQTT, audit.
     */
    private DeviceResponse applyCommand(Device device, String command, String actor, String auditAction) {
        device.setStateValue(DeviceStateJson.merge(device.getStateValue(), command));
        Device updatedDevice = deviceRepository.save(device);

        pendingCommands.put(device.getId(), new PendingCommand(command, Instant.now()));
        mqttGatewayService.publishCommand(device.getZone(), device.getType(), command);

        auditService.log(actor, auditAction, device.getName() + " (" + device.getZone().name() + ")");
        return DeviceResponse.fromEntity(updatedDevice);
    }

    /**
     * Vrai si ce statut est l'écho tardif d'une commande antérieure à la dernière.
     */
    private boolean isStaleEcho(Device device, String statusPayload) {
        PendingCommand pending = pendingCommands.get(device.getId());
        if (pending == null) {
            return false;
        }
        if (Duration.between(pending.sentAt(), Instant.now()).compareTo(COMMAND_GRACE) > 0) {
            pendingCommands.remove(device.getId(), pending);
            return false;
        }
        return !DeviceStateJson.statusMatchesCommand(device.getType(), pending.payload(), statusPayload);
    }

    /**
     * Répercute en BDD une modification d'état reçue en écoute depuis le broker MQTT (status topic).
     *
     * @param zone La zone de l'appareil.
     * @param type Le type de l'appareil.
     * @param statePayload Le nouvel état reçu.
     */
    @Override
    @Transactional
    public void updateDeviceStatus(ZoneType zone, DeviceType type, String statePayload) {
        // Recherche des équipements correspondant à cette zone et ce type
        List<Device> devices = deviceRepository.findByZoneAndType(zone, type);

        // Mise à jour de chacun des appareils trouvés
        for (Device device : devices) {
            if (ACTUATORS.contains(type) && isStaleEcho(device, statePayload)) {
                log.info("Statut MQTT ignoré pour '{}' (écho d'une commande antérieure) : {}",
                        device.getName(), statePayload);
                continue;
            }

            // Front montant d'un capteur (repos -> détection) : on mémorise l'état précédent
            boolean wasTriggered = isTriggered(type, device.getStateValue());

            // Actualisation du statut sérialisé
            device.setStateValue(statePayload);
            // Indique que l'appareil est actif et en ligne
            device.setIsOnline(true);
            // Sauvegarde des modifications
            deviceRepository.save(device);

            log.info("Mise à jour état reçu MQTT pour '{}' ({}) : {}", device.getName(), zone, statePayload);

            if (!wasTriggered && isTriggered(type, statePayload)) {
                raiseSensorAlert(device);
            }
        }
    }

    @Override
    @Transactional
    public void setSensorState(ZoneType zone, DeviceType type, boolean triggered) {
        List<Device> sensors = (type == null
                ? deviceRepository.findByZone(zone)
                : deviceRepository.findByZoneAndType(zone, type)).stream()
                .filter(d -> SENSORS.contains(d.getType()))
                .toList();

        for (Device sensor : sensors) {
            if (isTriggered(sensor.getType(), sensor.getStateValue()) == triggered) {
                continue;
            }
            String patch = sensorPatch(sensor.getType(), triggered);
            sensor.setStateValue(DeviceStateJson.merge(sensor.getStateValue(), patch));
            deviceRepository.save(sensor);
            // La maquette 3D applique l'ordre et renverra le même état : pas de nouveau front montant
            mqttGatewayService.publishCommand(zone, sensor.getType(), patch);
            log.info("Capteur '{}' ({}) : {}", sensor.getName(), zone, triggered ? "détection" : "retour au repos");

            if (triggered) {
                raiseSensorAlert(sensor);
            }
        }
    }

    private static String sensorPatch(DeviceType type, boolean triggered) {
        return switch (type) {
            case SMOKE_SENSOR -> triggered ? "{\"alert\":true,\"ppm\":560}" : "{\"alert\":false,\"ppm\":25}";
            case WATER_LEAK -> "{\"leak_detected\":" + triggered + "}";
            default -> "{\"motion\":" + triggered + "}";
        };
    }

    /**
     * Republie sur les topics /set l'état mémorisé en BDD de tous les actionneurs,
     * afin qu'une maquette 3D qui vient de se connecter affiche l'état réel de la maison.
     */
    @Override
    @Transactional(readOnly = true)
    public void publishActuatorStates() {
        List<Device> actuators = deviceRepository.findAll().stream()
                .filter(d -> ACTUATORS.contains(d.getType()) && d.getStateValue() != null)
                .toList();

        for (Device device : actuators) {
            mqttGatewayService.publishCommand(device.getZone(), device.getType(), device.getStateValue());
        }
        log.info("Synchronisation maquette : {} états d'actionneurs republiés", actuators.size());
    }

    /**
     * Indique si le payload d'un capteur correspond à une détection active.
     */
    private boolean isTriggered(DeviceType type, String payload) {
        if (payload == null) {
            return false;
        }
        return switch (type) {
            case SMOKE_SENSOR -> SMOKE_ALERT.matcher(payload).find();
            case WATER_LEAK -> WATER_ALERT.matcher(payload).find();
            case PIR -> MOTION_ALERT.matcher(payload).find();
            default -> false;
        };
    }

    /**
     * Crée l'alerte correspondant à une détection remontée par un capteur (maquette 3D ou capteur réel)
     * et applique la règle Si/Alors du cahier des charges pour l'incendie.
     */
    private void raiseSensorAlert(Device device) {
        ZoneType zone = device.getZone();
        // Routines « Si capteur alors... », même si l'alerte est dédoublonnée
        eventPublisher.publishEvent(
                new SensorTriggeredEvent(device.getId(), device.getName(), device.getType(), zone));

        boolean recentAlert = alertRepository.existsByZoneAndIsResolvedFalseAndTimestampAfter(
                zone, LocalDateTime.now().minusSeconds(ALERT_DEDUP_SECONDS));

        if (!recentAlert) {
            AlertSeverity severity = device.getType() == DeviceType.PIR ? AlertSeverity.WARNING : AlertSeverity.CRITICAL;
            String message = switch (device.getType()) {
                case SMOKE_SENSOR -> "Fumée détectée : " + device.getName();
                case WATER_LEAK -> "Fuite d'eau détectée : " + device.getName();
                default -> "Mouvement détecté : " + device.getName();
            };
            Alert saved = alertRepository.save(Alert.builder()
                    .zone(zone)
                    .severity(severity)
                    .message(message)
                    .isResolved(false)
                    .build());
            eventPublisher.publishEvent(new AlertCreatedEvent(saved.getId(), zone, severity, message));
            auditService.log("CAPTEUR_MQTT", "ALERTE_CAPTEUR", message);
            log.warn("Alerte capteur créée [{}] {} : {}", severity, zone, message);
        }

        // Mode "Sécurité Incendie" : si fumée détectée -> déverrouiller les issues et ouvrir les volets
        if (device.getType() == DeviceType.SMOKE_SENSOR) {
            routineService.triggerPresetScenario(PresetScenario.SECURITE_INCENDIE, "SYSTEM_AUTO_INCENDIE");
        }
    }
}
