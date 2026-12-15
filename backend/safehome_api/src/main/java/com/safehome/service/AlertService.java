package com.safehome.service;

import com.safehome.dto.request.alert.SimulateIncidentRequest;
import com.safehome.dto.response.alert.AlertResponse;
import com.safehome.model.enums.AlertSeverity;
import com.safehome.model.enums.ZoneType;

import java.util.List;

/**
 * Contrat de service pour la gestion des alertes et incidents en temps réel (Écran 2).
 * Respecte le principe d'Inversion des Dépendances (DIP) de SOLID.
 */
public interface AlertService {

    /**
     * Récupère l'ensemble des alertes par ordre antéchronologique (les plus récentes en premier).
     *
     * @return Liste ordonnée de AlertResponse.
     */
    List<AlertResponse> getAllAlerts();

    /**
     * Récupère uniquement les alertes actives non résolues.
     *
     * @return Liste des alertes non résolues.
     */
    List<AlertResponse> getActiveAlerts();

    /**
     * Récupère les alertes filtrées par zone.
     *
     * @param zone La pièce ciblée.
     * @return Liste d'alertes de la zone.
     */
    List<AlertResponse> getAlertsByZone(ZoneType zone);

    /**
     * Récupère les alertes filtrées par niveau de gravité.
     *
     * @param severity Le degré de sévérité (INFO, WARNING, CRITICAL).
     * @return Liste d'alertes correspondantes.
     */
    List<AlertResponse> getAlertsBySeverity(AlertSeverity severity);

    /**
     * Simule un incident domestique (Mode Démo : Fuite d'eau, Fumée, Intrusion).
     * Enregistre l'alerte en BDD, publie l'état sur MQTT et trace l'événement dans l'audit.
     *
     * @param request Paramètres de simulation d'incident.
     * @param userEmail Utilisateur ayant initié la simulation.
     * @return L'alerte créée et persistée.
     */
    AlertResponse simulateIncident(SimulateIncidentRequest request, String userEmail);

    /**
     * Déclenche immédiatement l'alarme d'urgence générale.
     * Active le buzzer MQTT, allume tous les éclairages en alerte,
     * crée une alerte CRITICAL et consigne dans l'audit.
     *
     * @param userEmail Utilisateur ayant pressé le bouton d'urgence.
     * @return L'alerte CRITICAL générée.
     */
    AlertResponse triggerEmergency(String userEmail);

    /**
     * Marque une alerte comme acquittée / résolue.
     *
     * @param id Identifiant de l'alerte.
     * @param userEmail Utilisateur ayant résolu l'incident.
     * @return L'alerte mise à jour.
     */
    AlertResponse resolveAlert(Long id, String userEmail);

    /**
     * Résout toutes les alertes actives et remet les capteurs au repos.
     *
     * @param userEmail Email de l'utilisateur qui acquitte.
     * @return Le nombre d'alertes résolues.
     */
    int resolveAllAlerts(String userEmail);
}
