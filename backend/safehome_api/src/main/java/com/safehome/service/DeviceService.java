package com.safehome.service;

import com.safehome.dto.request.device.DeviceCommandRequest;
import com.safehome.dto.response.device.DeviceResponse;
import com.safehome.model.enums.DeviceType;
import com.safehome.model.enums.ZoneType;

import java.util.List;

/**
 * Contrat de service pour la gestion des équipements et capteurs de la maison (Écran 1).
 * Respecte SOLID en déléguant la persistance au DeviceRepository et la transmission IoT au MqttGatewayService.
 */
public interface DeviceService {

    /**
     * Récupère la liste de tous les équipements enregistrés.
     *
     * @return Liste de DeviceResponse.
     */
    List<DeviceResponse> getAllDevices();

    /**
     * Récupère la liste des équipements situés dans une pièce ou zone donnée.
     *
     * @param zone La zone ciblée (SALON, CUISINE, CHAMBRE, GARAGE).
     * @return Liste de DeviceResponse filtrée.
     */
    List<DeviceResponse> getDevicesByZone(ZoneType zone);

    /**
     * Récupère la liste des équipements selon leur type matériel.
     *
     * @param type Le type d'appareil (LIGHT, LOCK, etc.).
     * @return Liste de DeviceResponse filtrée.
     */
    List<DeviceResponse> getDevicesByType(DeviceType type);

    /**
     * Récupère un équipement par son identifiant unique.
     *
     * @param id L'identifiant de l'équipement.
     * @return Le DeviceResponse trouvé.
     */
    DeviceResponse getDeviceById(Long id);

    /**
     * Exécute une commande de contrôle sur un équipement actionneur.
     * Met à jour l'état en base, publie la commande via MQTT et enregistre l'action dans l'audit.
     *
     * @param id L'identifiant de l'appareil à piloter.
     * @param request La commande à transmettre.
     * @param userEmail L'email de l'utilisateur qui a déclenché la commande.
     * @return L'état mis à jour de l'appareil.
     */
    DeviceResponse sendCommand(Long id, DeviceCommandRequest request, String userEmail);

    /**
     * Met à jour le statut réel d'un équipement suite à un retour MQTT (status topic).
     *
     * @param zone La zone de l'appareil.
     * @param type Le type de l'appareil.
     * @param statePayload Le nouvel état reçu.
     */
    void updateDeviceStatus(ZoneType zone, DeviceType type, String statePayload);

    /**
     * Republie l'état des actionneurs sur MQTT (synchronisation initiale de la maquette 3D).
     */
    void publishActuatorStates();

    /**
     * Applique une commande issue d'une automatisation (routine, moteur d'événements),
     * avec la même logique que sendCommand (fusion de l'état, MQTT, audit).
     *
     * @param id Identifiant de l'équipement.
     * @param command Payload de la commande (JSON partiel ou commande brute).
     * @param actor Origine de l'action, inscrite dans l'audit.
     */
    void applyAutomationCommand(Long id, String command, String actor);

    /**
     * Force l'état des capteurs d'une zone (détection ou retour au repos), met à jour la base,
     * renvoie l'ordre à la maquette 3D et applique la logique de front montant.
     *
     * @param zone La zone concernée.
     * @param type Le type de capteur (SMOKE_SENSOR, WATER_LEAK, PIR) ; null = tous les capteurs.
     * @param triggered true pour une détection, false pour le retour au repos.
     */
    void setSensorState(ZoneType zone, DeviceType type, boolean triggered);
}
