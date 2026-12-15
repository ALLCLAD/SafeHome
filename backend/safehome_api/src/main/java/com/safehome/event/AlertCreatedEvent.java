package com.safehome.event;

import com.safehome.model.enums.AlertSeverity;
import com.safehome.model.enums.ZoneType;

/**
 * Publié à chaque nouvelle alerte enregistrée. Déclenche l'envoi des notifications push.
 */
public record AlertCreatedEvent(Long alertId, ZoneType zone, AlertSeverity severity, String message) {
}
